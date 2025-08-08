defmodule Sms.Repo.Migrations.UpdateUnknowJobInParent do
  use Ecto.Migration

  def up do
    execute """
    UPDATE public.parents
    SET job = 'unknown'
    WHERE job NOT IN (
        'unknown',
        'worker',
        'farmer',
        'teacher',
        'doctor',
        'chef',
        'glass_cutter',
        'tailor',
        'barber',
        'sculptor',
        'electrician',
        'goldsmith',
        'motor_mechanician',
        'salon',
        'locksmith',
        'construction_worker',
        'hairdresser',
        'soldier',
        'employee',
        'bank_employee',
        'police_officer',
        'journalist',
        'civil_servants',
        'death',
        'security_chief',
        'housewife',
        'motor_driver',
        'taxi_driver',
        'seller',
        'security',
        'personal_business',
        'planter',
        'driver',
        'laundry'
    )
    """
  end

  def down do
    # no need to revert
  end
end
