import CoreGraphics

public func cgColorToHex(_ color: CGColor?) -> String? {
    guard let color = color,
          let components = color.converted(
              to: CGColorSpaceCreateDeviceRGB(),
              intent: .defaultIntent,
              options: nil
          )?.components,
          components.count >= 3
    else { return nil }

    let r = Int(round(components[0] * 255))
    let g = Int(round(components[1] * 255))
    let b = Int(round(components[2] * 255))
    return String(format: "#%02X%02X%02X", r, g, b)
}
