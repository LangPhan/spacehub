Geocoder.configure(lookup: :test)

Geocoder::Lookup::Test.set_default_stub(
  [
    {
      "coordinates" => [1.2809, 103.8545],
      "address" => "10 Marina Boulevard, Singapore",
      "city" => "Singapore",
      "country" => "Singapore"
    }
  ]
)
