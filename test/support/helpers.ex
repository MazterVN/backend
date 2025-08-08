defmodule Sms.Support.Helpers do
  alias Sms.FeatureCase
  alias Sms.GeneratedGraphQL

  def create(doc, vars, actor) do
    Utils.Absinthe.data(
      doc,
      SmsWeb.GraphqlSchema,
      variables: vars,
      actor: actor,
      context: %{language: :en}
    )
  end

  def create_study_year(at) when is_integer(at) do
    list_kh_names = ["១៩៩០-១៩៩១", "១៩៩០-១៩៩២"]
    list_en_names = ["1990-1991", "1990-1992"]
    doc = GeneratedGraphQL.create_related_study_year()

    id = Ash.UUID.generate()
    km_id = Ash.UUID.generate()
    en_id = Ash.UUID.generate()
    begins_at = "#{1990 + at}-01-01"
    ends_at = "#{1991 + at}-12-31"
    km_name = Enum.at(list_kh_names, at)
    en_name = Enum.at(list_en_names, at)

    variables = %{
      input: %{
        id: id,
        name: "Master Record",
        language: "KM",
        begins_at: begins_at,
        ends_at: ends_at,
        study_years: [
          %{
            id: km_id,
            name: km_name,
            language: "KM",
            begins_at: begins_at,
            ends_at: ends_at
          },
          %{
            id: en_id,
            name: en_name,
            language: "EN",
            begins_at: begins_at,
            ends_at: ends_at
          }
        ]
      }
    }

    data = create(doc, variables, FeatureCase.test_actor())

    {:ok,
     %{
       id: id,
       km_id: km_id,
       en_id: en_id,
       km_name: km_name,
       en_name: en_name,
       begins_at: begins_at,
       ends_at: ends_at,
       variables: variables,
       data: data
     }}
  end

  def create_study_year(_at) do
    {:error, :invalid_argument}
  end

  def create_subject(at) when is_integer(at) do
    list_kh_names = ["(មុខវិជ្ជា)"]
    list_en_names = ["(Subject)"]
    doc = GeneratedGraphQL.create_related_subject()

    id = Ash.UUID.generate()
    km_id = Ash.UUID.generate()
    en_id = Ash.UUID.generate()
    km_name = Enum.at(list_kh_names, at)
    en_name = Enum.at(list_en_names, at)

    variables = %{
      input: %{
        id: id,
        name: "Master Record",
        language: "KM",
        subjects: [
          %{
            id: km_id,
            name: km_name,
            language: "KM"
          },
          %{
            id: en_id,
            name: en_name,
            language: "EN"
          }
        ]
      }
    }

    data = create(doc, variables, FeatureCase.test_actor())

    {:ok,
     %{
       id: id,
       km_id: km_id,
       en_id: en_id,
       en_name: en_name,
       km_name: km_name,
       variables: variables,
       data: data
     }}
  end

  def create_subject(_at) do
    {:error, :invalid_argument}
  end

  def create_day_of_week(at) when is_integer(at) do
    list_kh_names = ["(ថ្ងៃក្នុងសប្តាហ៍)"]
    list_en_names = ["(DaysOfWeek)"]
    doc = GeneratedGraphQL.create_related_days_of_weeks()

    id = Ash.UUID.generate()
    km_id = Ash.UUID.generate()
    en_id = Ash.UUID.generate()
    km_name = Enum.at(list_kh_names, at)
    en_name = Enum.at(list_en_names, at)

    variables = %{
      input: %{
        id: id,
        name: "Master Record",
        language: "KM",
        days_of_weeks: [
          %{
            id: km_id,
            name: km_name,
            language: "KM"
          },
          %{
            id: en_id,
            name: en_name,
            language: "EN"
          }
        ]
      }
    }

    data = create(doc, variables, FeatureCase.test_actor())

    {:ok,
     %{
       id: id,
       km_id: km_id,
       en_id: en_id,
       en_name: en_name,
       km_name: km_name,
       variables: variables,
       data: data
     }}
  end

  def create_day_of_week(_at) do
    {:error, :invalid_argument}
  end

  def create_months_of_year(at) when is_integer(at) do
    list_kh_names = ["(ខែទាំងដបពីរ)"]
    list_en_names = ["(TwelveOfMonths)"]
    doc = GeneratedGraphQL.create_related_months_of_year()

    id = Ash.UUID.generate()
    km_id = Ash.UUID.generate()
    en_id = Ash.UUID.generate()
    km_name = Enum.at(list_kh_names, at)
    en_name = Enum.at(list_en_names, at)

    variables = %{
      input: %{
        id: id,
        name: "Master Record",
        language: "KM",
        months_of_years: [
          %{
            id: km_id,
            name: km_name,
            language: "KM"
          },
          %{
            id: en_id,
            name: en_name,
            language: "EN"
          }
        ]
      }
    }

    data = create(doc, variables, FeatureCase.test_actor())

    {:ok,
     %{
       id: id,
       km_id: km_id,
       en_id: en_id,
       en_name: en_name,
       km_name: km_name,
       variables: variables,
       data: data
     }}
  end

  def create_months_of_year(_at) do
    {:error, :invalid_argument}
  end

  def create_grade_level(at) when is_integer(at) do
    list_kh_names = ["(និទ្ទេស)"]
    list_en_names = ["(GradeLevel)"]
    doc = GeneratedGraphQL.create_related_grade_level()

    id = Ash.UUID.generate()
    km_id = Ash.UUID.generate()
    en_id = Ash.UUID.generate()
    km_name = Enum.at(list_kh_names, at)
    en_name = Enum.at(list_en_names, at)

    variables = %{
      input: %{
        id: id,
        name: "Master Record",
        language: "KM",
        grade_levels: [
          %{
            id: km_id,
            name: km_name,
            language: "KM"
          },
          %{
            id: en_id,
            name: en_name,
            language: "EN"
          }
        ]
      }
    }

    data = create(doc, variables, FeatureCase.test_actor())

    {:ok,
     %{
       id: id,
       km_id: km_id,
       en_id: en_id,
       en_name: en_name,
       km_name: km_name,
       variables: variables,
       data: data
     }}
  end

  def create_grade_level(_at) do
    {:error, :invalid_argument}
  end

  def create_score_type(at) when is_integer(at) do
    list_kh_names = ["(ប្រភេទពិន្ទុ)"]
    list_en_names = ["(ScoreType)"]
    doc = GeneratedGraphQL.create_related_score_type()

    id = Ash.UUID.generate()
    km_id = Ash.UUID.generate()
    en_id = Ash.UUID.generate()
    km_name = Enum.at(list_kh_names, at)
    en_name = Enum.at(list_en_names, at)

    variables = %{
      input: %{
        id: id,
        name: "Master Record",
        language: "KM",
        score_types: [
          %{
            id: km_id,
            name: km_name,
            language: "KM"
          },
          %{
            id: en_id,
            name: en_name,
            language: "EN"
          }
        ]
      }
    }

    data = create(doc, variables, FeatureCase.test_actor())

    {:ok,
     %{
       id: id,
       km_id: km_id,
       en_id: en_id,
       en_name: en_name,
       km_name: km_name,
       variables: variables,
       data: data
     }}
  end

  def create_score_type(_at) do
    {:error, :invalid_argument}
  end

  def create_relative(at) when is_integer(at) do
    list_kh_names = ["(សាច់ញាតិ)"]
    list_en_names = ["(Relative)"]
    doc = GeneratedGraphQL.create_related_relative()

    id = Ash.UUID.generate()
    km_id = Ash.UUID.generate()
    en_id = Ash.UUID.generate()
    km_name = Enum.at(list_kh_names, at)
    en_name = Enum.at(list_en_names, at)

    variables = %{
      input: %{
        id: id,
        name: "Master Record",
        language: "KM",
        relatives: [
          %{
            id: km_id,
            name: km_name,
            language: "KM"
          },
          %{
            id: en_id,
            name: en_name,
            language: "EN"
          }
        ]
      }
    }

    data = create(doc, variables, FeatureCase.test_actor())

    {:ok,
     %{
       id: id,
       km_id: km_id,
       en_id: en_id,
       en_name: en_name,
       km_name: km_name,
       variables: variables,
       data: data
     }}
  end

  def create_relative(_at) do
    {:error, :invalid_argument}
  end

  def create_drop_reason(at) when is_integer(at) do
    list_kh_names = ["(មូលហេតុឈប់)"]
    list_en_names = ["(DropReason)"]
    doc = GeneratedGraphQL.create_related_drop_reason()

    id = Ash.UUID.generate()
    km_id = Ash.UUID.generate()
    en_id = Ash.UUID.generate()
    km_name = Enum.at(list_kh_names, at)
    en_name = Enum.at(list_en_names, at)

    variables = %{
      input: %{
        id: id,
        name: "Master Record",
        language: "KM",
        drop_reasons: [
          %{
            id: km_id,
            name: km_name,
            language: "KM"
          },
          %{
            id: en_id,
            name: en_name,
            language: "EN"
          }
        ]
      }
    }

    data = create(doc, variables, FeatureCase.test_actor())

    {:ok,
     %{
       id: id,
       km_id: km_id,
       en_id: en_id,
       en_name: en_name,
       km_name: km_name,
       variables: variables,
       data: data
     }}
  end

  def create_drop_reason(_at) do
    {:error, :invalid_argument}
  end

  def create_register_reason(at) when is_integer(at) do
    list_kh_names = ["(មូលហេតុចុះឈ្មោះ)"]
    list_en_names = ["(RegisterReason)"]
    doc = GeneratedGraphQL.create_related_register_reason()

    id = Ash.UUID.generate()
    km_id = Ash.UUID.generate()
    en_id = Ash.UUID.generate()
    km_name = Enum.at(list_kh_names, at)
    en_name = Enum.at(list_en_names, at)

    variables = %{
      input: %{
        id: id,
        name: "Master Record",
        language: "KM",
        register_reasons: [
          %{
            id: km_id,
            name: km_name,
            language: "KM"
          },
          %{
            id: en_id,
            name: en_name,
            language: "EN"
          }
        ]
      }
    }

    data = create(doc, variables, FeatureCase.test_actor())

    {:ok,
     %{
       id: id,
       km_id: km_id,
       en_id: en_id,
       en_name: en_name,
       km_name: km_name,
       variables: variables,
       data: data
     }}
  end

  def create_register_reason(_at) do
    {:error, :invalid_argument}
  end

  def create_service_name(at) when is_integer(at) do
    list_kh_names = ["១៣ ក", "១៣ ខ", "១៣ គ", "១៣ ឃ"]
    list_en_names = ["13 A", "13 B", "13 C", "13 D"]
    doc = GeneratedGraphQL.create_related_service_name()

    id = Ash.UUID.generate()
    km_id = Ash.UUID.generate()
    en_id = Ash.UUID.generate()
    km_name = Enum.at(list_kh_names, at)
    en_name = Enum.at(list_en_names, at)

    variables = %{
      input: %{
        id: id,
        name: "Master Record",
        language: "KM",
        service_names: [
          %{
            id: km_id,
            name: km_name,
            language: "KM"
          },
          %{
            id: en_id,
            name: en_name,
            language: "EN"
          }
        ]
      }
    }

    data = create(doc, variables, FeatureCase.test_actor())

    {:ok,
     %{
       id: id,
       km_id: km_id,
       en_id: en_id,
       en_name: en_name,
       km_name: km_name,
       variables: variables,
       data: data
     }}
  end

  def create_service_name(_at) do
    {:error, :invalid_argument}
  end

  def create_service_type(at) when is_integer(at) do
    list_kh_names = ["ប្រភេទសេវាកម្ម"]
    list_en_names = ["Service type"]
    doc = GeneratedGraphQL.create_related_service_type()

    id = Ash.UUID.generate()
    km_id = Ash.UUID.generate()
    en_id = Ash.UUID.generate()
    km_name = Enum.at(list_kh_names, at)
    en_name = Enum.at(list_en_names, at)

    variables = %{
      input: %{
        id: id,
        name: "Master Record",
        language: "KM",
        service_types: [
          %{
            id: km_id,
            name: km_name,
            language: "KM"
          },
          %{
            id: en_id,
            name: en_name,
            language: "EN"
          }
        ]
      }
    }

    data = create(doc, variables, FeatureCase.test_actor())

    {:ok,
     %{
       id: id,
       km_id: km_id,
       en_id: en_id,
       en_name: en_name,
       km_name: km_name,
       variables: variables,
       data: data
     }}
  end

  def create_service_type(_at) do
    {:error, :invalid_argument}
  end

  def create_service(at) when is_integer(at) do
    doc = GeneratedGraphQL.create_related_upsert_service()
    id = Ash.UUID.generate()
    list_names = ["តេស្ដ សេវាកម្ម"]
    list_descriptions = ["Test Service"]
    begins_at = "#{1990 + at}-01-01"
    ends_at = "#{1991 + at}-12-31"

    {:ok, study_year} = create_study_year(0)

    service_names =
      Enum.map(0..3, fn i ->
        {:ok, service_name} = create_service_name(i)
        service_name
      end)

    service_fee_ids = [
      Ash.UUID.generate(),
      Ash.UUID.generate(),
      Ash.UUID.generate(),
      Ash.UUID.generate()
    ]

    service_detail_ids = [Ash.UUID.generate(), Ash.UUID.generate(), Ash.UUID.generate()]

    variables = %{
      input: %{
        id: id,
        name: Enum.at(list_names, at),
        description: Enum.at(list_descriptions, at),
        begins_at: begins_at,
        ends_at: ends_at,
        study_year_id: study_year.id,
        type: "TRANSPORT",
        service_details: [
          %{
            id: Enum.at(service_detail_ids, 0),
            service_name_id: Enum.at(service_names, 0).id
          },
          %{
            id: Enum.at(service_detail_ids, 1),
            service_name_id: Enum.at(service_names, 1).id
          },
          %{
            id: Enum.at(service_detail_ids, 2),
            service_name_id: Enum.at(service_names, 2).id
          }
        ],
        service_fees: [
          %{
            id: Enum.at(service_fee_ids, 0),
            month_repeat: 1,
            price: 1,
            fixed_discount: 1
          },
          %{
            id: Enum.at(service_fee_ids, 1),
            month_repeat: 3,
            price: 3,
            fixed_discount: 3
          },
          %{
            id: Enum.at(service_fee_ids, 2),
            month_repeat: 6,
            price: 6,
            fixed_discount: 6
          },
          %{
            id: Enum.at(service_fee_ids, 3),
            month_repeat: 12,
            price: 12,
            fixed_discount: 12
          }
        ]
      }
    }

    data = create(doc, variables, FeatureCase.test_actor())

    {:ok,
     %{
       id: id,
       variables: variables,
       data: data,
       service_detail_ids: service_detail_ids,
       service_fee_ids: service_fee_ids,
       service_names: service_names
     }}
  end

  def create_service(_at) do
    {:error, :invalid_argument}
  end
end
