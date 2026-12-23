require "test_helper"

class PricingTest < ActionDispatch::IntegrationTest
  test "the price list is public and indexable" do
    get "/pricing"
    assert_response :success
    assert_includes response.body, "Committee"
    assert_match(/index/, response.headers["X-Robots-Tag"])
    assert_no_match(/noindex/, response.headers["X-Robots-Tag"])
  end

  test "a plan with a Stripe link shows a subscribe button, otherwise get in touch" do
    get "/pricing"
    assert_no_match(/Get in touch/, response.body) # no contact address set, so no button
    ENV["CONTACT_EMAIL"] = "hello@example.test"
    get "/pricing"
    assert_includes response.body, "Get in touch"
    assert_includes response.body, "mailto:hello@example.test"
    ENV["STRIPE_LINK_COMMITTEE_MONTH"] = "https://buy.stripe.com/test_abc"
    get "/pricing"
    assert_includes response.body, "https://buy.stripe.com/test_abc"
  ensure
    ENV.delete("STRIPE_LINK_COMMITTEE_MONTH")
    ENV.delete("CONTACT_EMAIL")
  end
end
