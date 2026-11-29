


class RecommendationsController < ApplicationController
  def show
    # 選択された曲を取得
    selected_ids = Array(params[:song_ids]).reject(&:blank?)
    @selected_songs = Song.where(id: selected_ids)

    # 選択された曲に付いているタグを集める
    tag_ids = @selected_songs.joins(:tags)
                             .distinct
                             .pluck("tags.id")

    # 共通タグが多い曲を最大10曲おすすめする
    @recommendations = if tag_ids.any?
      Song.joins(:tags)
          .where(tags: { id: tag_ids })
          .where(release_year: 1980..2014)
          .where.not(id: selected_ids)
          .select("songs.*, COUNT(tags.id) AS matching_tags_count")
          .group("songs.id")
          .order(Arel.sql("matching_tags_count DESC, RANDOM()"))
          .limit(10)
          .to_a
    else
      []
    end
  end
end

