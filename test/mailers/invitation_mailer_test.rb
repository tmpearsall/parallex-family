require "test_helper"

class InvitationMailerTest < ActionMailer::TestCase
  PW = "Str0ng!Pass#1".freeze

  def organizer(family, name)
    u = User.create!(email: "o-#{SecureRandom.hex(3)}@example.test", password: PW, name: name)
    family.memberships.create!(user: u, role: "organizer")
    u
  end

  def invite(family, inviter, role: "member", person: nil)
    inv, raw = Invitation.issue!(family: family, email: "cousin@example.test", role: role, person: person, invited_by: inviter)
    InvitationMailer.with(invitation: inv, url: "https://www.example.org/invite/#{raw}", inviter: inviter).invite
  end

  def text_of(mail) = (mail.text_part&.body || mail.body).to_s

  test "it names who invited, who organizes, the plan and the role, and says nothing about the platform" do
    family = Family.create!(name: "Smith Family")
    thea = organizer(family, "Dana")
    family.reunions.create!(title: "Smith Reunion 2027", starts_on: Date.new(2027, 7, 10), location_name: "Cape May")
    mail = invite(family, thea, role: "organizer")
    assert_equal "Dana invited you to Smith Family", mail.subject
    [ text_of(mail), mail.html_part&.body.to_s ].reject(&:empty?).each do |b|
      assert_includes b, "Organized by"
      assert_includes b, "Dana"
      assert_includes b, "Smith Reunion 2027"
      assert_includes b, "an organizer"
      assert_no_match(/parallex/i, b)
    end
    assert_equal [ thea.email ], mail.reply_to
  end

  test "an account named after the site is shown as an organizer, not repeated" do
    family = Family.create!(name: "Smith Family")
    mail = invite(family, organizer(family, "Smith Family"))
    assert_equal "An organizer invited you to Smith Family", mail.subject
    assert_no_match(/Smith Family invited you to Smith Family/, text_of(mail))
  end

  test "a linked person is greeted by first name" do
    family = Family.create!(name: "Greet Family")
    kid = family.people.create!(first_name: "Hawthorne")
    mail = invite(family, organizer(family, "Dana"), person: kid)
    assert_includes text_of(mail), "Hi Hawthorne,"
  end
end
