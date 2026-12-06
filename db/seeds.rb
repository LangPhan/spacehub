require "fileutils"
require "zlib"

def generate_png_banner(path, rgb_top, rgb_bottom)
  FileUtils.mkdir_p(File.dirname(path))
  return path if File.exist?(path)

  # Attempt rich gradient banner via ImageMagick first
  cmd = [
    "convert", "-size", "1200x600",
    "gradient:#{rgb_top}-#{rgb_bottom}",
    "-fill", "rgba(255,255,255,0.10)",
    "-draw", "circle 980,150 980,310",
    "-draw", "circle 200,470 200,590",
    path
  ]
  return path if system(*cmd, err: File::NULL, out: File::NULL) && File.exist?(path)

  # Pure-Ruby PNG fallback (zero external dependencies)
  width = 640
  height = 420
  r, g, b = rgb_top.delete("#").scan(/../).map { |hex| hex.to_i(16) }
  raw_row = ([0] + ([r, g, b] * width)).pack("C*")
  raw_data = raw_row * height
  compressed = Zlib::Deflate.deflate(raw_data)

  chunk = lambda do |type, data|
    [data.bytesize].pack("N") + type + data + [Zlib.crc32(type + data)].pack("N")
  end

  ihdr = [width, height, 8, 2, 0, 0, 0].pack("NNCCCCC")
  png = "\x89PNG\r\n\x1a\n".b + chunk.call("IHDR", ihdr) + chunk.call("IDAT", compressed) + chunk.call("IEND", "".b)
  File.binwrite(path, png)
  path
end

puts "Seeding users..."
User.find_or_create_by!(email: "admin@spacehub.io") do |u|
  u.full_name = "Marcus Tan (Admin)"
  u.password = "Password123!"
  u.password_confirmation = "Password123!"
  u.role = :admin
  u.phone = "+65 9123 4567"
end

sg_host = User.find_or_create_by!(email: "host@spacehub.io") do |u|
  u.full_name = "Elena Tan (SG Ventures)"
  u.password = "Password123!"
  u.password_confirmation = "Password123!"
  u.role = :host
  u.phone = "+65 8234 5678"
end

vn_host = User.find_or_create_by!(email: "host.vn@spacehub.io") do |u|
  u.full_name = "Minh Nguyen (Saigon Spaces)"
  u.password = "Password123!"
  u.password_confirmation = "Password123!"
  u.role = :host
  u.phone = "+84 909 123 456"
end

customer = User.find_or_create_by!(email: "customer@spacehub.io") do |u|
  u.full_name = "Alex Lim"
  u.password = "Password123!"
  u.password_confirmation = "Password123!"
  u.role = :customer
  u.phone = "+65 9876 5432"
end

reviewer_two = User.find_or_create_by!(email: "claire.wong@spacehub.io") do |u|
  u.full_name = "Claire Wong"
  u.password = "Password123!"
  u.password_confirmation = "Password123!"
  u.role = :customer
  u.phone = "+65 9345 1122"
end

puts "Seeding amenities..."
amenities_data = [
  ["High-Speed Wi-Fi", "bi-wifi"],
  ["4K Projector & Screen", "bi-projector"],
  ["Whiteboard Wall", "bi-easel"],
  ["Specialty Coffee Bar", "bi-cup-hot"],
  ["Podcast & Audio Rig", "bi-mic"],
  ["Ergonomic Standing Desks", "bi-laptop"],
  ["Acoustic Phone Booths", "bi-telephone"],
  ["Catering Available", "bi-basket"],
  ["Event Stage & PA", "bi-megaphone"],
  ["24/7 Keycard Access", "bi-key"]
]

amenities = amenities_data.each_with_object({}) do |(name, icon), map|
  map[name] = Amenity.find_or_create_by!(name: name) { |a| a.icon = icon }
end

puts "Seeding curated spaces across Singapore & Vietnam..."
spaces_catalog = [
  {
    host: sg_host,
    name: "Marina Bay Executive Loft",
    category: :meeting_room,
    capacity: 18,
    hourly_rate: 135.00,
    currency: "SGD",
    address: "10 Marina Boulevard, Tower 2",
    city: "Singapore",
    country: "Singapore",
    latitude: 1.2809,
    longitude: 103.8545,
    description: "Floor-to-ceiling panoramic views over Marina Bay Sands. Equipped with dual 4K displays, acoustic glass walls, and specialty espresso bar for executive board meetings.",
    amenities: ["High-Speed Wi-Fi", "4K Projector & Screen", "Whiteboard Wall", "Specialty Coffee Bar"],
    palette: ["#0f3d5e", "#0d9488"]
  },
  {
    host: sg_host,
    name: "Raffles Place FinTech Hub",
    category: :coworking,
    capacity: 35,
    hourly_rate: 48.00,
    currency: "SGD",
    address: "One Raffles Place, Level 24",
    city: "Singapore",
    country: "Singapore",
    latitude: 1.2844,
    longitude: 103.8513,
    description: "High-energy coworking floor in the heart of Singapore CBD with ergonomic standing desks, fiber redundancy, and soundproof call booths.",
    amenities: ["High-Speed Wi-Fi", "Ergonomic Standing Desks", "Acoustic Phone Booths", "24/7 Keycard Access"],
    palette: ["#1e3a5f", "#2563eb"]
  },
  {
    host: sg_host,
    name: "Orchard Skyline Townhall",
    category: :event_hall,
    capacity: 120,
    hourly_rate: 280.00,
    currency: "SGD",
    address: "290 Orchard Road, Paragon Suite",
    city: "Singapore",
    country: "Singapore",
    latitude: 1.3037,
    longitude: 103.8355,
    description: "Column-free keynote auditorium ideal for product launches, demo days, and regional summits directly above Orchard MRT.",
    amenities: ["High-Speed Wi-Fi", "4K Projector & Screen", "Event Stage & PA", "Catering Available"],
    palette: ["#134e4a", "#0f766e"]
  },
  {
    host: sg_host,
    name: "Bugis Heritage Creative Studio",
    category: :studio,
    capacity: 14,
    hourly_rate: 95.00,
    currency: "SGD",
    address: "42 Kandahar Street, Kampong Glam",
    city: "Singapore",
    country: "Singapore",
    latitude: 1.3020,
    longitude: 103.8599,
    description: "Sunlit shophouse loft tailored for podcast recording, video shoots, and design sprints in historic Kampong Glam.",
    amenities: ["High-Speed Wi-Fi", "Podcast & Audio Rig", "Specialty Coffee Bar", "Whiteboard Wall"],
    palette: ["#312e81", "#0d9488"]
  },
  {
    host: sg_host,
    name: "Tanjong Pagar Boardroom Suite",
    category: :meeting_room,
    capacity: 12,
    hourly_rate: 110.00,
    currency: "SGD",
    address: "70 Anson Road, Hub Synergy",
    city: "Singapore",
    country: "Singapore",
    latitude: 1.2738,
    longitude: 103.8454,
    description: "Quiet, confidential boardroom tailored for investor briefings, legal workshops, and quarterly sprint planning.",
    amenities: ["High-Speed Wi-Fi", "4K Projector & Screen", "Whiteboard Wall", "Acoustic Phone Booths"],
    palette: ["#0c4a6e", "#0284c7"]
  },
  {
    host: sg_host,
    name: "One-North DeepTech Lab",
    category: :coworking,
    capacity: 28,
    hourly_rate: 42.00,
    currency: "SGD",
    address: "71 Ayer Rajah Crescent, LaunchPad",
    city: "Singapore",
    country: "Singapore",
    latitude: 1.2974,
    longitude: 103.7872,
    description: "Collaborative engineering workspace inside Singapore's JTC LaunchPad startup cluster with 24/7 access.",
    amenities: ["High-Speed Wi-Fi", "Ergonomic Standing Desks", "Specialty Coffee Bar", "24/7 Keycard Access"],
    palette: ["#1e293b", "#059669"]
  },
  {
    host: vn_host,
    name: "Saigon Bitexco Innovation Lounge",
    category: :coworking,
    capacity: 40,
    hourly_rate: 32.00,
    currency: "SGD",
    address: "2 Hai Trieu, Ben Nghe, District 1",
    city: "Ho Chi Minh City",
    country: "Vietnam",
    latitude: 10.7717,
    longitude: 106.7044,
    description: "Premium District 1 coworking space for cross-border Singapore-Vietnam engineering teams with dual-ISP fiber.",
    amenities: ["High-Speed Wi-Fi", "Ergonomic Standing Desks", "Acoustic Phone Booths", "Specialty Coffee Bar"],
    palette: ["#0f3d5e", "#0284c7"]
  },
  {
    host: vn_host,
    name: "Thao Dien Garden Workshop",
    category: :studio,
    capacity: 22,
    hourly_rate: 65.00,
    currency: "SGD",
    address: "28 Thao Dien, Thu Duc City",
    city: "Ho Chi Minh City",
    country: "Vietnam",
    latitude: 10.8045,
    longitude: 106.7318,
    description: "Lush riverside villa converted into a sunlit design thinking studio and podcast production space.",
    amenities: ["High-Speed Wi-Fi", "Whiteboard Wall", "Podcast & Audio Rig", "Catering Available"],
    palette: ["#065f46", "#0d9488"]
  },
  {
    host: vn_host,
    name: "Nguyen Hue Summit Hall",
    category: :event_hall,
    capacity: 90,
    hourly_rate: 190.00,
    currency: "SGD",
    address: "68 Nguyen Hue, District 1",
    city: "Ho Chi Minh City",
    country: "Vietnam",
    latitude: 10.7745,
    longitude: 106.7037,
    description: "Modern event venue overlooking Nguyen Hue walking street, ready for tech meetups and hackathons.",
    amenities: ["High-Speed Wi-Fi", "4K Projector & Screen", "Event Stage & PA", "Catering Available"],
    palette: ["#1e3a8a", "#0d9488"]
  },
  {
    host: vn_host,
    name: "Ba Dinh Diplomatic Boardroom",
    category: :meeting_room,
    capacity: 14,
    hourly_rate: 78.00,
    currency: "SGD",
    address: "54 Lieu Giai, Ba Dinh",
    city: "Hanoi",
    country: "Vietnam",
    latitude: 21.0319,
    longitude: 105.8126,
    description: "Executive Grade-A meeting suite in central Ba Dinh featuring enterprise video conferencing and concierge service.",
    amenities: ["High-Speed Wi-Fi", "4K Projector & Screen", "Whiteboard Wall", "Specialty Coffee Bar"],
    palette: ["#0f3d5e", "#475569"]
  },
  {
    host: vn_host,
    name: "West Lake Creative Loft",
    category: :studio,
    capacity: 16,
    hourly_rate: 55.00,
    currency: "SGD",
    address: "18 Xuan Dieu, Tay Ho",
    city: "Hanoi",
    country: "Vietnam",
    latitude: 21.0616,
    longitude: 105.8258,
    description: "Tranquil West Lake loft for offsite engineering retreats, leadership coaching, and media production.",
    amenities: ["High-Speed Wi-Fi", "Podcast & Audio Rig", "Specialty Coffee Bar", "24/7 Keycard Access"],
    palette: ["#155e75", "#0d9488"]
  },
  {
    host: vn_host,
    name: "Han River Tech Commons",
    category: :coworking,
    capacity: 30,
    hourly_rate: 28.00,
    currency: "SGD",
    address: "255 Bach Dang, Hai Chau",
    city: "Da Nang",
    country: "Vietnam",
    latitude: 16.0678,
    longitude: 108.2244,
    description: "Bright riverfront coworking hub in Da Nang designed for remote developers and agile product squads.",
    amenities: ["High-Speed Wi-Fi", "Ergonomic Standing Desks", "Acoustic Phone Booths", "24/7 Keycard Access"],
    palette: ["#0369a1", "#059669"]
  }
]

seeded_spaces = spaces_catalog.each_with_index.map do |attrs, idx|
  space = Space.find_or_initialize_by(name: attrs[:name])
  space.assign_attributes(
    host: attrs[:host],
    category: attrs[:category],
    capacity: attrs[:capacity],
    hourly_rate: attrs[:hourly_rate],
    currency: attrs[:currency],
    address: attrs[:address],
    city: attrs[:city],
    country: attrs[:country],
    latitude: attrs[:latitude],
    longitude: attrs[:longitude],
    description: attrs[:description],
    status: :published
  )
  space.save!

  attrs[:amenities].each do |amenity_name|
    SpaceAmenity.find_or_create_by!(space: space, amenity: amenities.fetch(amenity_name))
  end

  if space.cover_image.blank?
    img_path = Rails.root.join("tmp", "seed_images", "space_#{idx + 1}.png").to_s
    generate_png_banner(img_path, attrs[:palette][0], attrs[:palette][1])
    File.open(img_path, "rb") do |file|
      space.cover_image = file
      space.save!
    end
  end

  space
end

unless Booking.exists?
  puts "Seeding historical & upcoming bookings..."
  28.times do |i|
    space = seeded_spaces[i % seeded_spaces.size]
    days_offset = i < 22 ? -(95 - (i * 4)) : (i - 20)
    start_t = (Time.current.beginning_of_day + days_offset.days + (9 + (i % 5)).hours)
    end_t = start_t + (2 + (i % 3)).hours

    pricing = Bookings::PricingCalculator.new(
      space: space,
      start_time: start_t,
      end_time: end_t,
      guests_count: [space.capacity, 4 + (i % 6)].min
    ).calculate

    status = if days_offset.negative?
               (i % 9).zero? ? :cancelled : :completed
             else
               (i % 4).zero? ? :pending : :confirmed
             end

    payment_status = case status
                     when :completed, :confirmed then :paid
                     when :cancelled then :refunded
                     else :unpaid
                     end

    booking = Booking.new(
      space: space,
      customer: i.even? ? customer : reviewer_two,
      start_time: start_t,
      end_time: end_t,
      guests_count: [space.capacity, 4 + (i % 6)].min,
      subtotal: pricing.subtotal,
      service_fee: pricing.service_fee,
      tax_amount: pricing.tax_amount,
      total_amount: pricing.total_amount,
      status: status,
      payment_status: payment_status,
      stripe_session_id: "seed_cs_#{i + 1}_#{SecureRandom.hex(4)}",
      stripe_payment_intent_id: payment_status == :paid ? "pi_seed_#{i + 1}" : nil,
      confirmed_at: payment_status == :paid ? start_t - 2.days : nil,
      created_at: start_t - 3.days,
      updated_at: start_t - 2.days
    )
    booking.allow_past_dates = true
    booking.save!
  end
end

puts "Seeding reviews..."
review_comments = [
  "Fast symmetrical fiber Wi-Fi and crystal-clear 4K display. Our Singapore leadership offsite ran effortlessly.",
  "Super responsive host, spotless room, and great specialty coffee right outside the boardroom.",
  "Ideal acoustic privacy for sprint planning and client calls. Will definitely book again.",
  "Great natural lighting and ergonomic seating. Easy MRT access and smooth check-in."
]

seeded_spaces.each_with_index do |space, idx|
  reviewer = idx.even? ? customer : reviewer_two
  Review.find_or_create_by!(space: space, user: reviewer) do |r|
    r.rating = (idx % 4).zero? ? 4 : 5
    r.comment = review_comments[idx % review_comments.size]
  end
  space.recalculate_average_rating!
end

puts "Done! Users=#{User.count}, Amenities=#{Amenity.count}, Spaces=#{Space.count}, Bookings=#{Booking.count}, Reviews=#{Review.count}"
