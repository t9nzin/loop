class ReviewsController < ApplicationController
  before_action :authenticate_user!, except: [ :index, :show ]
  before_action :set_review, only: [ :show, :edit, :update, :destroy ]
  before_action :authorize_user!, only: [ :edit, :update, :destroy ]

  def index
    @reviews = Review.includes(:anime, :user).all
  end

  def show
  end

  def new
    @review = Review.new
  end

  def create
    @review = current_user.reviews.build(review_params)
    if @review.save
      redirect_to @review, notice: "Review created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @review.update(review_params)
      redirect_to @review, notice: "Review updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @review.destroy
    redirect_to reviews_path, notice: "Review deleted successfully."
  end

  private

  def set_review
    @review = Review.includes(:anime, :user).find(params[:id])
  end

  def authorize_user!
    redirect_to reviews_path, alert: "Not authorized" unless @review.user == current_user
  end

  def review_params
    params.require(:review).permit(:anime_id, :rating, :comment)
  end
end
