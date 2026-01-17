class ForkRequestsController < ApplicationController
  before_action :require_login!
  before_action :set_game
  before_action :set_fork_request, only: %i[accept decline]

  def create
    move_record = @game.move_records.find(params.require(:move_record_id))

    requester_side = @game.side_for(current_user)
    return forbidden unless requester_side

    opponent = opponent_for(requester_side)

    # If there's no opponent, fork immediately into a solo game.
    if @game.solo? || opponent.nil?
      forked_game = Game.create!(
        fen: move_record.fen_after,
        mode: :solo,
        white_user: current_user,
        black_user: current_user
      )

      return respond_with_navigation_to(forked_game)
    end

    fork_request = ForkRequest.new(
      source_game: @game,
      source_move_record: move_record,
      requester: current_user,
      opponent: opponent,
      source_fen: move_record.fen_after,
      status: :pending
    )

    if fork_request.save
      broadcast_incoming_modal_to(opponent, fork_request)
      respond_with_notice_modal("Fork request sent")
    else
      respond_with_notice_modal(fork_request.errors.full_messages.to_sentence, type: :error)
    end
  end

  def accept
    return forbidden unless current_user.id == @fork_request.opponent_id
    return unprocessable unless @fork_request.pending?

    forked_game = nil

    ForkRequest.transaction do
      @fork_request.lock!
      return unprocessable unless @fork_request.pending?

      forked_game = Game.create!(
        fen: @fork_request.source_fen_after,
        mode: :multiplayer,
        white_user: @fork_request.source_game.white_user,
        black_user: @fork_request.source_game.black_user
      )

      @fork_request.update!(status: :accepted, forked_game: forked_game)
    end

    broadcast_redirect_to(@fork_request.requester, forked_game)

    respond_with_navigation_to(forked_game)
  end

  def decline
    return forbidden unless current_user.id == @fork_request.opponent_id
    return unprocessable unless @fork_request.pending?

    @fork_request.update!(status: :declined)

    broadcast_notice_to(@fork_request.requester, "Fork request declined")

    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.update("modal", "") }
      format.html { redirect_to game_path(@game), notice: "Fork request declined" }
    end
  end

  private

  def set_game
    @game = Game.find_by!(share_hash: params[:game_share_hash])
  end

  def set_fork_request
    @fork_request = @game.fork_requests.find(params[:id])
  end

  def opponent_for(requester_side)
    case requester_side
    when :white
      @game.black_user
    when :black
      @game.white_user
    end
  end

  def forbidden
    respond_to do |format|
      format.turbo_stream { head :forbidden }
      format.html { redirect_to sign_in_path, alert: "Not authorized" }
    end
  end

  def unprocessable
    respond_to do |format|
      format.turbo_stream { head :unprocessable_content }
      format.html { redirect_to game_path(@game), alert: "Unable to process fork request" }
    end
  end

  def broadcast_incoming_modal_to(user, fork_request)
    Turbo::StreamsChannel.broadcast_replace_to(
      user,
      target: "modal",
      html: ApplicationController.render(
        partial: "fork_requests/incoming_modal",
        locals: { fork_request: fork_request }
      )
    )
  end

  def broadcast_notice_to(user, message, type: :notice)
    Turbo::StreamsChannel.broadcast_replace_to(
      user,
      target: "modal",
      html: ApplicationController.render(
        partial: "fork_requests/notice_modal",
        locals: { message: message, type: type }
      )
    )
  end

  def broadcast_redirect_to(user, forked_game)
    Turbo::StreamsChannel.broadcast_replace_to(
      user,
      target: "modal",
      html: ApplicationController.render(
        partial: "fork_requests/redirecting",
        locals: { url: game_path(forked_game) }
      )
    )
  end

  def respond_with_notice_modal(message, type: :notice)
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "modal",
          partial: "fork_requests/notice_modal",
          locals: { message: message, type: type }
        )
      end
      format.html { redirect_to game_path(@game), notice: message }
    end
  end

  def respond_with_navigation_to(game)
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "modal",
          partial: "fork_requests/redirecting",
          locals: { url: game_path(game) }
        )
      end
      format.html { redirect_to game_path(game) }
    end
  end
end
