# Turns a family's two chosen colors into the whole page palette, and checks the choice is readable.
# Colors are "#rrggbb". With neither chosen, the family keeps the app's own look (and its dark mode).
module Appearance
  DEFAULT_ACCENT = "#8e2a6b"
  DEFAULT_BACKGROUND = "#fbf6f9"
  HEX = /\A#[0-9a-f]{6}\z/
  MIN_CONTRAST = 3.0 # accent against background: links and buttons stay visible

  module_function

  def normalize(value)
    v = value.to_s.strip.downcase
    v = "##{v}" if v.match?(/\A[0-9a-f]{6}\z/)
    v.presence
  end

  def rgb(hex) = hex.delete("#").scan(/../).map { |c| c.to_i(16) }

  def hex(parts) = "#" + parts.map { |c| format("%02x", c.round.clamp(0, 255)) }.join

  def luminance(color)
    rgb(color).map { |c| c /= 255.0; c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4 }
              .then { |r, g, b| 0.2126 * r + 0.7152 * g + 0.0722 * b }
  end

  def contrast(a, b)
    hi, lo = [ luminance(a), luminance(b) ].max, [ luminance(a), luminance(b) ].min
    (hi + 0.05) / (lo + 0.05)
  end

  # t = share of the first color
  def mix(a, b, t) = hex(rgb(a).zip(rgb(b)).map { |x, y| x * t + y * (1 - t) })

  def dark?(color) = luminance(color) < 0.18

  def readable_on(color) = contrast(color, "#ffffff") >= contrast(color, "#111111") ? "#ffffff" : "#111111"

  # The CSS variables to set on the page, as a style string, or nil when the family chose nothing.
  def style(accent, background)
    return nil if accent.blank? && background.blank?
    acc = accent.presence || DEFAULT_ACCENT
    bg = background.presence || DEFAULT_BACKGROUND
    fg = dark?(bg) ? "#f5f5f5" : "#1a1a1a"
    card = dark?(bg) ? mix("#ffffff", bg, 0.06) : mix("#ffffff", bg, 0.7)
    {
      "--bg" => bg, "--fg" => fg, "--mut" => mix(fg, bg, 0.65), "--rule" => mix(fg, bg, 0.14), "--card" => card,
      "--acc" => acc, "--acc-fg" => readable_on(acc), "--chip" => mix(acc, bg, 0.12)
    }.map { |k, v| "#{k}:#{v}" }.join(";")
  end
end
