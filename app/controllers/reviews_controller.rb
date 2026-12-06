class ReviewsController < ApplicationController
  before_action :authenticate_user!

  def create
    @space = Space.find_by!(slug: params.expect(:space_slug))
    @review = @space.reviews.new(review_params.merge(user: current_user))
    authorize! :create, @review

    if @review.save
      redirect_to space_path(@space), notice: "Thank you for reviewing #{@space.name}."
    else
      redirect_to space_path(@space), alert: @review.errors.full_messages.to_sentence
    end
  end

  def destroy
    @space = Space.find_by!(slug: params.expect(:space_slug))
    @review = @space.reviews.find(params.expect(:id))
    authorize! :destroy, @review
    @review.destroy!

    redirect_to space_path(@space), notice: "Review removed."
  end

  private

  def review_params
    params.expect(review: %i[rating comment])
  end
end
