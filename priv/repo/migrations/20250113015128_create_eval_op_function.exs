defmodule Sms.Repo.Migrations.CreateEvalOpFunction do
  use Ecto.Migration

  def up do
    execute """
    CREATE OR REPLACE FUNCTION eval_op(
      value1 double precision,
      op varchar,
      value2 double precision
    )
    RETURNS boolean AS $$
    BEGIN
      RETURN CASE op
        WHEN '>=' THEN value1 >= value2
        WHEN '>' THEN value1 > value2
        WHEN '<=' THEN value1 <= value2
        WHEN '<' THEN value1 < value2
        WHEN '=' THEN value1 = value2
        ELSE false
      END;
    END;
    $$ LANGUAGE plpgsql IMMUTABLE;
    """
  end

  def down do
    execute "DROP FUNCTION IF EXISTS eval_op(double precision, varchar, double precision);"
  end
end
