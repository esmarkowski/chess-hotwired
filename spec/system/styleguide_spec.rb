require "rails_helper"

RSpec.describe "Styleguide", type: :system do
  before do
    driven_by(:selenium_chrome_headless)
  end

  describe "Colors page" do
    it "displays the semantic color tokens page" do
      visit styleguide_colors_path

      expect(page).to have_content("Semantic Color Tokens")
      expect(page).to have_content("42 tokens across text, surface, border, and ring categories")
    end

    it "displays all token sections" do
      visit styleguide_colors_path

      # Text tokens section
      expect(page).to have_content("Text Tokens")
      expect(page).to have_content("12 tokens for text content")

      # Surface tokens section
      expect(page).to have_content("Surface Tokens")

      # Border tokens section
      expect(page).to have_content("Border Tokens")

      # Ring tokens section (if present)
      # Note: Ring tokens might be in a separate section or combined
    end

    it "shows token examples with their class names" do
      visit styleguide_colors_path

      # Check for token class names in the page
      expect(page).to have_content("text-primary")
      expect(page).to have_content("text-secondary")
      expect(page).to have_content("text-tertiary")
    end

    it "has a theme toggle button" do
      visit styleguide_colors_path

      expect(page).to have_button("Toggle Theme")
    end
  end

  describe "Dark mode functionality", js: true do
    it "starts in light mode by default" do
      visit styleguide_colors_path
      
      # Clear any saved theme preference
      page.execute_script("localStorage.removeItem('theme')")
      
      # Reload to apply the cleared state
      visit styleguide_colors_path

      # Check that the html element doesn't have the 'dark' class
      expect(page).to have_css("html:not(.dark)", visible: false)
    end

    it "toggles to dark mode when button is clicked" do
      visit styleguide_colors_path
      
      # Clear any saved theme preference and reload
      page.execute_script("localStorage.removeItem('theme')")
      visit styleguide_colors_path

      # Initial state - light mode
      expect(page).to have_css("html:not(.dark)", visible: false)

      # Click toggle button
      find("button", text: "Toggle Theme").click

      # Should now be in dark mode
      expect(page).to have_css("html.dark", visible: false)
    end

    it "toggles back to light mode when clicked again" do
      visit styleguide_colors_path
      
      # Clear any saved theme preference and reload
      page.execute_script("localStorage.removeItem('theme')")
      visit styleguide_colors_path

      # Toggle to dark
      find("button", text: "Toggle Theme").click
      expect(page).to have_css("html.dark", visible: false)

      # Toggle back to light
      find("button", text: "Toggle Theme").click
      expect(page).to have_css("html:not(.dark)", visible: false)
    end

    it "persists dark mode preference after page reload" do
      visit styleguide_colors_path
      
      # Clear any saved theme preference and reload
      page.execute_script("localStorage.removeItem('theme')")
      visit styleguide_colors_path

      # Toggle to dark mode
      find("button", text: "Toggle Theme").click
      expect(page).to have_css("html.dark", visible: false)

      # Reload the page
      visit styleguide_colors_path

      # Dark mode should persist
      expect(page).to have_css("html.dark", visible: false)
    end

    it "persists light mode preference after page reload" do
      visit styleguide_colors_path
      
      # Clear any saved theme preference and reload
      page.execute_script("localStorage.removeItem('theme')")
      visit styleguide_colors_path

      # Start in light mode (default)
      expect(page).to have_css("html:not(.dark)", visible: false)

      # Toggle to dark
      find("button", text: "Toggle Theme").click
      expect(page).to have_css("html.dark", visible: false)

      # Toggle back to light
      find("button", text: "Toggle Theme").click
      expect(page).to have_css("html:not(.dark)", visible: false)

      # Reload the page
      visit styleguide_colors_path

      # Light mode should persist
      expect(page).to have_css("html:not(.dark)", visible: false)
    end

    it "stores theme preference in localStorage" do
      visit styleguide_colors_path
      
      # Clear any saved theme preference and reload
      page.execute_script("localStorage.removeItem('theme')")
      visit styleguide_colors_path

      # Toggle to dark mode
      find("button", text: "Toggle Theme").click

      # Check localStorage
      theme = page.evaluate_script("localStorage.getItem('theme')")
      expect(theme).to eq("dark")

      # Toggle back to light
      find("button", text: "Toggle Theme").click

      # Check localStorage again
      theme = page.evaluate_script("localStorage.getItem('theme')")
      expect(theme).to eq("light")
    end
  end

  describe "Token display", js: true do
    it "displays token cards with appropriate styling" do
      visit styleguide_colors_path

      # Check that token cards have proper structure
      within("#text-tokens") do
        expect(page).to have_css(".bg-surface")
        expect(page).to have_css(".rounded-lg")
        expect(page).to have_css(".border")
      end
    end

    it "shows code examples for each token" do
      visit styleguide_colors_path

      # Should have code elements showing class names
      expect(page).to have_css("code.font-mono")
    end
  end

  describe "Page structure and navigation" do
    it "has a sticky header with toggle button" do
      visit styleguide_colors_path

      # Check for sticky header
      expect(page).to have_css(".sticky.top-0")

      # Verify header contains the title and toggle
      within(".sticky.top-0") do
        expect(page).to have_content("Semantic Color Tokens")
        expect(page).to have_button("Toggle Theme")
      end
    end

    it "uses semantic HTML structure" do
      visit styleguide_colors_path

      # Check for proper section structure
      expect(page).to have_css("section#text-tokens")
      expect(page).to have_css("h2")
      expect(page).to have_css("code")
    end
  end

  describe "Visual regression protection", js: true do
    it "applies semantic color tokens correctly" do
      visit styleguide_colors_path

      # Clear any saved theme preference and reload
      page.execute_script("localStorage.removeItem('theme')")
      visit styleguide_colors_path

      # Verify page has all main token sections visible
      expect(page).to have_css("#text-tokens")
      expect(page).to have_css("#surface-tokens")
      expect(page).to have_css("#border-tokens")
      expect(page).to have_css("#ring-tokens")

      # Verify tokens display with proper structure
      within("#text-tokens") do
        expect(page).to have_css(".bg-surface")
        expect(page).to have_css("code")
      end

      # Toggle to dark mode and verify it applies without errors
      find("button", text: "Toggle Theme").click
      expect(page).to have_css("html.dark", visible: false)

      # Verify page structure remains intact in dark mode
      expect(page).to have_css("#text-tokens")
      expect(page).to have_content("Semantic Color Tokens")
    end
  end
end
