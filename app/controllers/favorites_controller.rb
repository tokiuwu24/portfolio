class FavoritesController < ApplicationController
  before_action :require_authentication

  def index
    @favorites = Current.user.favorites.includes(song: :tags)
  end

  def create
    song = Song.find(params[:song_id])

    favorite = Current.user.favorites.find_or_create_by(song: song)

    if favorite.persisted?
      redirect_after_favorite_change("お気に入りに追加しました！")
    else
      redirect_back fallback_location: root_path,
                    alert: "お気に入りに追加できませんでした。"
    end
  end

  def destroy
    favorite = Current.user.favorites.find(params[:id])
    favorite.destroy

    redirect_after_favorite_change("お気に入りを解除しました。")
  end

  private

  def redirect_after_favorite_change(message)
    if params[:recommendation_ids].present?
      redirect_to recommendations_path(
        song_ids: Array(params[:song_ids]),
        recommendation_ids: Array(params[:recommendation_ids])
      ), notice: message
    else
      redirect_back fallback_location: root_path,
                    notice: message
    end
  end
end