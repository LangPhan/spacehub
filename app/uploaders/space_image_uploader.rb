class SpaceImageUploader < CarrierWave::Uploader::Base
  include CarrierWave::MiniMagick

  storage(ENV["AWS_ACCESS_KEY_ID"].present? && ENV["AWS_BUCKET"].present? ? :fog : :file)

  def store_dir
    "uploads/#{model.class.to_s.underscore}/#{mounted_as}/#{model.id}"
  end

  def default_url(*_args)
    "/images/space-placeholder.svg"
  end

  version :thumb do
    process resize_to_fill: [300, 200]
  end

  version :card do
    process resize_to_fill: [640, 420]
  end

  version :hero do
    process resize_to_fill: [1200, 600]
  end

  def extension_allowlist
    %w[jpg jpeg png webp]
  end

  def size_range
    (1.byte)..(5.megabytes)
  end
end
