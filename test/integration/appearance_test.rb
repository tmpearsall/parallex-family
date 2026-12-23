require "test_helper"

class AppearanceTest < ActionDispatch::IntegrationTest
  PNG = ("\x89PNG\r\n\x1a\n".b + "x" * 40)

  def upload(bytes, name, type)
    f = Tempfile.new([ "up", File.extname(name) ], binmode: true)
    f.write(bytes); f.flush
    Rack::Test::UploadedFile.new(f.path, type, true, original_filename: name)
  end

  test "an organizer sets colors, and the whole family sees them" do
    boss = member(role: "organizer")
    sign_in boss
    patch appearance_path(family: family.slug), params: { accent: "#1f6feb", background: "#ffffff" }
    assert_redirected_to appearance_path(family: family.slug)
    assert_equal "#1f6feb", family.reload.accent
    get family_home_path(family: family.slug)
    assert_match(/--acc:#1f6feb/, response.body)
    assert_match(/data-theme="light"/, response.body)
    assert_match(/--acc-fg:#ffffff/, response.body)
  end

  test "a family that chose nothing keeps the standard look" do
    sign_in member(role: "organizer")
    get family_home_path(family: family.slug)
    assert_no_match(/--acc:/, response.body)
    assert_no_match(/data-theme="light"/, response.body)
  end

  test "the pickers left at the defaults are not a choice" do
    sign_in member(role: "organizer")
    patch appearance_path(family: family.slug), params: { accent: Appearance::DEFAULT_ACCENT, background: Appearance::DEFAULT_BACKGROUND }
    assert_nil family.reload.accent
    assert_nil family.background
  end

  test "colors too close to each other are refused" do
    sign_in member(role: "organizer")
    patch appearance_path(family: family.slug), params: { accent: "#f5f5f5", background: "#ffffff" }
    assert_response :unprocessable_entity
    assert_match(/too close/, response.body)
    assert_nil family.reload.accent
  end

  test "a dark background gets light text, and readable button text" do
    style = Appearance.style("#ffd166", "#101820")
    assert_match(/--fg:#f5f5f5/, style)
    assert_match(/--acc-fg:#111111/, style)
  end

  test "a logo and an icon upload, show in the page, and are served" do
    sign_in member(role: "organizer")
    patch appearance_path(family: family.slug), params: { logo: upload(PNG, "logo.png", "image/png"), favicon: upload(PNG, "fav.png", "image/png") }
    assert_redirected_to appearance_path(family: family.slug)
    get family_home_path(family: family.slug)
    assert_match(%r{class="logo" src="/f/rowe/brand/logo}, response.body)
    assert_match(%r{rel="icon" href="/f/rowe/brand/favicon}, response.body)
    get brand_path(family: family.slug, kind: "logo")
    assert_response :success
    assert_equal "image/png", response.media_type
    assert_equal PNG.b, response.body.b
  end

  test "the logo is public, since browsers ask for the icon before sign-in" do
    family.family_assets.create!(kind: "favicon", content_type: "image/png", data: PNG)
    get brand_path(family: family.slug, kind: "favicon")
    assert_response :success
    get brand_path(family: "nobody", kind: "favicon")
    assert_response :not_found
  end

  test "only images are accepted: a script renamed .png is refused, SVG is refused, size is capped" do
    sign_in member(role: "organizer")
    patch appearance_path(family: family.slug), params: { logo: upload("<svg onload=alert(1)></svg>", "logo.png", "image/png") }
    assert_response :unprocessable_entity
    patch appearance_path(family: family.slug), params: { logo: upload(PNG + "x" * (FamilyAsset::MAX_BYTES + 10), "big.png", "image/png") }
    assert_response :unprocessable_entity
    assert_equal 0, family.family_assets.count
  end

  test "an image can be removed and colors reset" do
    sign_in member(role: "organizer")
    family.update!(accent: "#1f6feb")
    family.family_assets.create!(kind: "logo", content_type: "image/png", data: PNG)
    patch appearance_path(family: family.slug), params: { remove_logo: "1", reset_colors: "1" }
    assert_equal 0, family.family_assets.count
    assert_nil family.reload.accent
  end

  test "members cannot change the look, and another family's organizer cannot either" do
    sign_in member
    patch appearance_path(family: family.slug), params: { accent: "#1f6feb" }
    assert_response :forbidden
    other = make_family("Other")
    sign_in member(role: "organizer", fam: other)
    patch appearance_path(family: family.slug), params: { accent: "#1f6feb" }
    assert_response :not_found
    assert_nil family.reload.accent
  end

  test "one family's look does not appear in another's pages" do
    family.update!(accent: "#1f6feb")
    other = make_family("Other")
    sign_in member(role: "organizer", fam: other)
    get family_home_path(family: other.slug)
    assert_no_match(/1f6feb/, response.body)
  end
end
