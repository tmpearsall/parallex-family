# The page a new member sees first. The home page sends them here until they press the button once; after that it
# is only a page they can open again (the guide links to it).
class WelcomesController < TenantController
  def show
  end

  def create
    current_membership.update_column(:welcomed_at, Time.current) if current_membership.welcomed_at.nil?
    redirect_to family_home_path
  end
end
