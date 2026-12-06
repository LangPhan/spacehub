class SitemapsController < ApplicationController
  def index
    @spaces = Space.published.select(:slug, :updated_at).order(updated_at: :desc)
    respond_to do |format|
      format.xml
    end
  end
end
