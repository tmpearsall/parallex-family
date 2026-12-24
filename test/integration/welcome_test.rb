require "test_helper"

class WelcomeTest < ActionDispatch::IntegrationTest
  test "a new member is sent to the welcome page first" do
    sign_in member(welcomed: false)
    get family_home_path(family: family.slug)
    assert_redirected_to welcome_path(family: family.slug)
    follow_redirect!
    assert_response :success
    assert_match(/Welcome to #{Regexp.escape(family.name)}/, response.body)
    assert_match(/Find yourself/, response.body)
  end

  test "pressing the button marks them welcomed and the home page opens" do
    user = member(welcomed: false)
    sign_in user
    post welcome_path(family: family.slug)
    assert_redirected_to family_home_path(family: family.slug)
    assert_not_nil user.memberships.first.reload.welcomed_at
    get family_home_path(family: family.slug)
    assert_response :success
  end

  test "someone who is already welcomed goes straight to the home page" do
    sign_in member
    get family_home_path(family: family.slug)
    assert_response :success
  end

  test "the welcome page can be opened again without changing anything" do
    sign_in member
    get welcome_path(family: family.slug)
    assert_response :success
  end

  test "only an organizer sees the organizer note" do
    sign_in member(role: "organizer", welcomed: false)
    get welcome_path(family: family.slug)
    assert_match(/You are an organizer/, response.body)

    delete destroy_user_session_path
    sign_in member(welcomed: false)
    get welcome_path(family: family.slug)
    assert_no_match(/You are an organizer/, response.body)
  end

  test "someone who joins with an invitation lands on the welcome page" do
    boss = member(role: "organizer")
    _inv, raw = Invitation.issue!(family: family, email: "newcomer@example.com", role: "member", invited_by: boss)
    post register_invitation_path(token: raw), params: { name: "Newcomer", password: "Abcdef1!xyz", password_confirmation: "Abcdef1!xyz" }
    assert_redirected_to family_home_path(family: family.slug)
    follow_redirect!
    assert_redirected_to welcome_path(family: family.slug)
    follow_redirect!
    assert_match(/Welcome to/, response.body)
  end

  test "another family's member cannot open this family's welcome page" do
    other = make_family("Other")
    sign_in member(fam: other)
    get welcome_path(family: family.slug)
    assert_response :not_found
  end
end
