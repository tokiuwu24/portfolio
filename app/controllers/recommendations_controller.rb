class RecommendationsController < ApplicationController
  allow_unauthenticated_access
  def show
    # 選択された曲を取得
    selected_ids = Array(params[:song_ids]).reject(&:blank?)
    @selected_songs = Song.where(id: selected_ids)

    # 直前におすすめした曲のIDを取得
    exclude_ids = Array(params[:exclude_ids]).reject(&:blank?)

    # 選択された曲に付いているタグを集める
    tag_ids = @selected_songs.joins(:tags)
                             .distinct
                             .pluck("tags.id")

    if tag_ids.any?
      # おすすめ候補を取得
      candidates = Song.joins(:tags)
                       .where(tags: { id: tag_ids })
                       .where(release_year: 1970..2014)
                       .where.not(id: selected_ids)
                       .select("songs.*, COUNT(tags.id) AS matching_tags_count")
                       .group("songs.id")
                       .order(Arel.sql("matching_tags_count DESC, RANDOM()"))

      # 直前のおすすめ曲をできるだけ避ける
      if exclude_ids.any?
        new_recommendations = candidates.where.not(id: exclude_ids)
                                        .limit(10)
                                        .to_a

        # 新しい候補が10曲に満たない場合は、前回の曲から補充
        if new_recommendations.length < 10
          remaining_count = 10 - new_recommendations.length

          previous_recommendations = candidates.where(id: exclude_ids)
                                               .limit(remaining_count)
                                               .to_a

          new_recommendations += previous_recommendations
        end

        @recommendations = new_recommendations
      else
        # 初回は通常どおり最大10曲
        @recommendations = candidates.limit(10).to_a
      end
    else
      @recommendations = []
    end
  end
end
