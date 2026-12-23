module AppearanceHelper
  # The address of a family's logo or favicon. Built by hand because the route helpers keep the /f/:family prefix
  # on this route even in a dedicated site, where every other address is shown without it.
  def brand_image_path(asset)
    base = Instance.dedicated? && asset.family.slug == Instance.family_slug ? "" : "/f/#{asset.family.slug}"
    "#{base}/brand/#{asset.kind}?v=#{asset.updated_at.to_i}"
  end
end
