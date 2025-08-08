defmodule Sms.Util.Report.Impl do
  @moduledoc """
  Implementation module for report utilities.
  """

  def extension(:pdf), do: ".pdf"
  def extension(:xlsx), do: ".xlsx"
  def extension(:docx), do: ".docx"
  def extension(_), do: ".pdf"

  def content_type(:pdf), do: "application/pdf"
  def content_type(:xlsx), do: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"

  def content_type(:docx),
    do: "application/vnd.openxmlformats-officedocument.wordprocessingml.document"

  def content_type(_), do: "application/pdf"
end
