module TailwindHelper
  # Button styles
  def btn_classes(variant = :primary, size = :md)
    base = "inline-flex items-center gap-2 font-semibold rounded-lg transition-all duration-200 no-underline"
    
    sizes = {
      sm: "px-4 py-2 text-sm",
      md: "px-6 py-3 text-base",
      lg: "px-8 py-4 text-lg"
    }
    
    variants = {
      primary: "bg-orange-500 text-white hover:bg-orange-600 hover:-translate-y-0.5 hover:shadow-lg",
      secondary: "bg-gray-200 text-gray-700 hover:bg-gray-300",
      success: "bg-green-600 text-white hover:bg-green-700 hover:-translate-y-0.5",
      danger: "bg-red-500 text-white hover:bg-red-600",
      outline: "bg-transparent border-2 border-gray-800 text-gray-800 hover:bg-gray-800 hover:text-white"
    }
    
    "#{base} #{sizes[size]} #{variants[variant]}"
  end

  # Badge styles for race states
  def badge_classes(status)
    base = "inline-flex items-center px-3 py-1 rounded-full text-xs font-semibold uppercase tracking-wide"
    
    variants = {
      "pending" => "bg-yellow-100 text-yellow-700",
      "ready" => "bg-blue-100 text-blue-700",
      "finished" => "bg-green-100 text-green-700"
    }
    
    "#{base} #{variants[status.to_s] || variants['pending']}"
  end

  # Card component classes
  def card_classes
    "bg-white rounded-xl shadow-md overflow-hidden"
  end

  def card_header_classes
    "px-6 py-5 border-b border-gray-200 bg-gray-50"
  end

  def card_body_classes
    "p-6"
  end

  # Form input classes
  def input_classes
    "w-full px-4 py-3 border-2 border-gray-200 rounded-lg text-base font-sans transition-all duration-200 focus:outline-none focus:border-orange-500 focus:ring-2 focus:ring-orange-500/20"
  end

  def label_classes
    "block mb-2 font-semibold text-gray-700"
  end

  # Place badge for race results
  def place_badge_classes(place)
    base = "inline-flex items-center justify-center w-10 h-10 rounded-full font-bold text-lg"
    
    case place
    when 1
      "#{base} bg-gradient-to-br from-yellow-400 to-yellow-200 text-yellow-800"
    when 2
      "#{base} bg-gradient-to-br from-gray-300 to-gray-100 text-gray-700"
    when 3
      "#{base} bg-gradient-to-br from-orange-400 to-orange-300 text-white"
    else
      "#{base} bg-gray-200 text-gray-600"
    end
  end

  # Lane number badge
  def lane_badge_classes
    "flex items-center justify-center w-12 h-12 bg-gray-800 text-white text-xl font-bold rounded-full"
  end
end
