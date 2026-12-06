xml.instruct! :xml, version: "1.0", encoding: "UTF-8"
xml.urlset xmlns: "http://www.sitemaps.org/schemas/sitemap/0.9" do
  xml.url do
    xml.loc root_url
    xml.changefreq "daily"
    xml.priority "1.0"
  end

  xml.url do
    xml.loc spaces_url
    xml.changefreq "daily"
    xml.priority "0.9"
  end

  @spaces.each do |space|
    xml.url do
      xml.loc space_url(space)
      xml.lastmod space.updated_at.iso8601
      xml.changefreq "weekly"
      xml.priority "0.8"
    end
  end
end
