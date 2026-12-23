# A workspace: one family's tree, households, reunions and forum. Nothing crosses between families.
class Family < ApplicationRecord
  RESERVED = %w[f new admin platform invite account users up assets].freeze

  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships
  has_many :invitations, dependent: :destroy
  has_many :households, dependent: :destroy
  has_many :people, dependent: :destroy
  has_many :announcements, dependent: :destroy
  has_one :slack_integration, dependent: :destroy
  has_many :slack_posts, dependent: :destroy
  has_many :membership_events, dependent: :destroy
  has_many :surveys, dependent: :destroy
  has_many :survey_opt_outs, dependent: :destroy
  has_many :relationships, dependent: :destroy
  has_many :reunions, dependent: :destroy
  has_many :events, dependent: :destroy
  has_many :email_deliveries, dependent: :destroy
  has_many :board_posts, dependent: :destroy
  has_many :family_assets, dependent: :destroy

  KINDS = %w[family group].freeze
  validates :kind, inclusion: { in: KINDS }
  validates :name, presence: true, length: { maximum: 80 }
  validates :slug, presence: true, length: { maximum: 40 }, format: { with: /\A[a-z0-9]+(-[a-z0-9]+)*\z/ },
                   uniqueness: true, exclusion: { in: RESERVED }
  validate :readable_colors
  before_validation do
    self.accent = Appearance.normalize(accent)
    self.background = Appearance.normalize(background)
    self.name = name.to_s.squish
    self.slug = slug.to_s.strip.downcase.presence || name.to_s.parameterize
  end

  def asset(kind) = family_assets.find_by(kind: kind)
  def custom_colors? = accent.present? || background.present?
  def color_style = Appearance.style(accent, background)

  def terms = Terms.for(kind)
  def to_param = slug

  private

  def readable_colors
    { accent: "Accent color", background: "Background color" }.each do |attr, label|
      v = self[attr]
      errors.add(attr, "(#{label.downcase}) must look like #8e2a6b") if v.present? && !v.match?(Appearance::HEX)
    end
    return if errors.any? || !custom_colors?
    acc = accent.presence || Appearance::DEFAULT_ACCENT
    bg = background.presence || Appearance::DEFAULT_BACKGROUND
    if Appearance.contrast(acc, bg) < Appearance::MIN_CONTRAST
      errors.add(:base, "The accent color is too close to the background color, so links and buttons would be hard to see. Pick colors that differ more")
    end
  end
end
