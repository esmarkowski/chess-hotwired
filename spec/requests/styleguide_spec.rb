require "rails_helper"

RSpec.describe "Styleguide", type: :request do
  describe "GET /styleguide/colors" do
    it "returns success" do
      get styleguide_colors_path
      expect(response).to have_http_status(:success)
    end

    it "includes semantic token section headers" do
      get styleguide_colors_path

      expect(response.body).to include("Semantic Color Tokens")
      expect(response.body).to include("Text Tokens")
    end

    it "includes text token class names" do
      get styleguide_colors_path

      # Primary text tokens
      expect(response.body).to include("text-primary")
      expect(response.body).to include("text-secondary")
      expect(response.body).to include("text-tertiary")
      expect(response.body).to include("text-disabled")
      expect(response.body).to include("text-inverse")

      # Brand text tokens
      expect(response.body).to include("text-brand")
      expect(response.body).to include("text-brand-emphasis")

      # Status text tokens
      expect(response.body).to include("text-success")
    end

    it "includes surface/background token class names" do
      get styleguide_colors_path

      expect(response.body).to include("bg-base").or include("bg-surface")
    end

    it "includes border token class names" do
      get styleguide_colors_path

      expect(response.body).to include("border-default").or include("border-subtle")
    end

    it "includes the theme toggle controller" do
      get styleguide_colors_path

      expect(response.body).to include("theme-toggle")
      expect(response.body).to include("Toggle Theme")
    end

    it "includes Stimulus controller data attributes" do
      get styleguide_colors_path

      expect(response.body).to include('data-controller="theme-toggle"')
      # The data-action attribute is HTML entity encoded in Slim output
      expect(response.body).to include('data-action="click-&gt;theme-toggle#toggle"').or(
        include('data-action="click->theme-toggle#toggle"')
      )
    end

    it "includes the toggle icon targets" do
      get styleguide_colors_path

      expect(response.body).to include('data-theme-toggle-target="lightIcon"')
      expect(response.body).to include('data-theme-toggle-target="darkIcon"')
    end

    it "includes proper page structure with sections" do
      get styleguide_colors_path

      expect(response.body).to include('section')
      expect(response.body).to include('id="text-tokens"').or include('#text-tokens')
    end

    it "includes code examples for tokens" do
      get styleguide_colors_path

      expect(response.body).to include('<code').or include('code')
    end

    it "does not require authentication" do
      # Ensure the page is accessible without login
      get styleguide_colors_path
      expect(response).to have_http_status(:success)
      expect(response).not_to redirect_to(sign_in_path)
    end
  end

  describe "Response headers and content type" do
    it "returns HTML content" do
      get styleguide_colors_path
      expect(response.content_type).to match(%r{text/html})
    end

    it "includes proper charset" do
      get styleguide_colors_path
      expect(response.content_type).to include("utf-8").or include("charset")
    end
  end

  describe "Error handling" do
    it "handles missing routes gracefully" do
      # In test environment, Rails returns 404 instead of raising RoutingError
      get "/styleguide/nonexistent"
      expect(response).to have_http_status(:not_found)
    end
  end
end
