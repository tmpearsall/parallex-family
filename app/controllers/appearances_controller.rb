# Organizers set the look of their own family: logo, favicon, accent and background colors.
class AppearancesController < TenantController
  before_action :organizer_only!

  def edit; end

  def update
    f = current_family
    if params[:reset_colors] == "1"
      f.accent = f.background = nil
    else
      # Colors the picker still shows at the app's own defaults are not a choice.
      chosen = ->(key, default) { (v = Appearance.normalize(params[key])) == default && f[key].blank? ? nil : v }
      f.accent = chosen.(:accent, Appearance::DEFAULT_ACCENT)
      f.background = chosen.(:background, Appearance::DEFAULT_BACKGROUND)
    end
    removals, assets = [], []
    FamilyAsset::KINDS.each do |kind|
      if params["remove_#{kind}"] == "1"
        removals << kind
      elsif (file = params[kind]).respond_to?(:read)
        asset = f.family_assets.find_or_initialize_by(kind: kind)
        asset.data = file.read(FamilyAsset::MAX_BYTES + 1)
        asset.content_type = FamilyAsset.detect(asset.data) || "application/octet-stream"
        assets << asset
      end
    end
    problems = []
    Family.transaction do
      if f.valid? & assets.map(&:valid?).all?
        f.save!
        f.family_assets.where(kind: removals).destroy_all
        assets.each(&:save!)
      else
        problems = f.errors.full_messages + assets.flat_map { |a| a.errors.full_messages }
        raise ActiveRecord::Rollback
      end
    end
    if problems.empty?
      redirect_to appearance_path, notice: "Saved."
    else
      flash.now[:alert] = problems.to_sentence
      render :edit, status: :unprocessable_entity
    end
  end
end
