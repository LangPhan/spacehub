require "rails_helper"

RSpec.describe "Spaces", type: :request do
  let!(:space) { create(:space, name: "Marina Executive Hub") }
  let!(:draft_space) { create(:space, :draft, name: "Hidden Draft") }

  it "renders public spaces index and published space details" do
    get spaces_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("SpaceExplorer")

    get space_path(space)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Marina Executive Hub")
    expect(response.body).to include("BookingCalculator")
  end

  it "prevents guests from viewing draft spaces" do
    get space_path(draft_space)
    expect(response).to redirect_to(root_path)
  end

  it "serves valid XML sitemap" do
    get sitemap_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include(space.slug)
  end
end
