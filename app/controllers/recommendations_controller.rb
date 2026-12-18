class RecommendationsController < ApplicationController
  allow_unauthenticated_access

  def show
    # 選択された曲を取得
    selected_ids = Array(params[:song_ids]).reject(&:blank?)
    @selected_songs = Song.where(id: selected_ids)

    # 選択された曲に付いているタグを集める
    tag_ids = @selected_songs.joins(:tags)
                             .distinct
                             .pluck("tags.id")

    # おすすめ候補を取得
    if tag_ids.any?
      candidates = Song.joins(:tags)
                       .where(tags: { id: tag_ids })
                       .where(release_year: 1970..2014)
                       .where.not(id: selected_ids)
                       .select("songs.*, COUNT(tags.id) AS matching_tags_count")
                       .group("songs.id")
                       .order(Arel.sql("matching_tags_count DESC, RANDOM()"))

      # お気に入り登録・解除後は同じおすすめ曲を表示
      recommendation_ids = Array(params[:recommendation_ids]).reject(&:blank?)

      if recommendation_ids.any?
        songs_by_id = candidates.where(id: recommendation_ids).index_by(&:id)

        @recommendations = recommendation_ids.filter_map do |id|
          songs_by_id[id.to_i]
        end
      else
        # シャッフル時は直前のおすすめ曲をできるだけ避ける
        exclude_ids = Array(params[:exclude_ids]).reject(&:blank?)

        if exclude_ids.any?
          new_recommendations = candidates.where.not(id: exclude_ids)
                                           .limit(10)
                                           .to_a

          if new_recommendations.length < 10
            remaining_count = 10 - new_recommendations.length

            previous_recommendations = candidates.where(id: exclude_ids)
                                                 .limit(remaining_count)
                                                 .to_a

            new_recommendations += previous_recommendations
          end

          @recommendations = new_recommendations
        else
          @recommendations = candidates.limit(10).to_a
        end
      end
    else
      @recommendations = []
    end

    # ログイン中のユーザーのお気に入りを取得
    if authenticated?
      @favorite_song_ids = Current.user.favorites.pluck(:song_id)
    else
      @favorite_song_ids = []
    end
  end
end
