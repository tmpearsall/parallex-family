# A family's logo and favicon. Public (a browser asks for the icon before anyone signs in); the images are not
# private, and the address holds no other data.
class BrandController < ApplicationController
  skip_before_action :authenticate_user!

  def show
    asset = FamilyAsset.joins(:family).find_by!(kind: params[:kind], families: { slug: params[:family] })
    expires_in 1.hour, public: true
    if stale?(etag: [ asset.id, asset.updated_at ], public: true)
      send_data asset.data, type: asset.content_type, disposition: "inline"
    end
  end
end
