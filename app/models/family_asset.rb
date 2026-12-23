# A family's logo or favicon, stored in the database.
class FamilyAsset < ApplicationRecord
  KINDS = %w[logo favicon].freeze
  MAX_BYTES = 512 * 1024
  belongs_to :family

  validates :kind, inclusion: { in: KINDS }
  validates :data, presence: true
  validate :checked_image

  # The type from the file's own first bytes, never from its name or what the browser claimed. SVG is refused:
  # it can carry scripts.
  def self.detect(bytes)
    b = bytes.to_s.b
    return "image/png" if b.start_with?("\x89PNG\r\n\x1a\n".b)
    return "image/jpeg" if b.start_with?("\xFF\xD8\xFF".b)
    return "image/gif" if b.start_with?("GIF87a".b, "GIF89a".b)
    return "image/webp" if b.byteslice(0, 4) == "RIFF" && b.byteslice(8, 4) == "WEBP"
    return "image/x-icon" if b.start_with?("\x00\x00\x01\x00".b)
    nil
  end

  private

  def checked_image
    return if data.blank?
    errors.add(:base, "The #{kind} file is larger than #{MAX_BYTES / 1024} KB.") if data.bytesize > MAX_BYTES
    errors.add(:base, "The #{kind} must be a PNG, JPEG, GIF, WebP or ICO image.") unless self.class.detect(data)
  end
end
