defmodule Sms.Factory do
  def seed(doc, vars, actor) do
    Utils.Absinthe.data(
      doc,
      SmsWeb.GraphqlSchema,
      variables: vars,
      actor: actor,
      context: %{language: :en}
    )
  end

  def transform_score_from_list(results, list_scores) do
    # Extract scores from all students into a flat list
    flat_scores =
      results
      |> Enum.flat_map(fn student ->
        Enum.map(student.scores, fn score ->
          %{id: score.id, score: score.score}
        end)
      end)

    # Check if we have the same number of scores as the provided list
    same_length? = length(flat_scores) == length(list_scores)

    if same_length? do
      # When lengths match, replace scores with values from list_scores
      Enum.zip(flat_scores, list_scores)
      |> Enum.map(fn {score_map, new_score} ->
        %{score_map | score: new_score}
      end)
    else
      # Return original scores when lengths don't match
      flat_scores
    end
  end
end
