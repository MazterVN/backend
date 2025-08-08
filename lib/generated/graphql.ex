defmodule Sms.GeneratedGraphQL do
  @doc "Generated GraphQL queries"

  def list_student_service_with_attendance_report() do
    """
    query ListStudentServiceWithAttendanceReport($datamanager: DatamanagerInput, $startDate: Date, $endDate: Date) {
      listStudentServices(
        datamanager: $datamanager
        startDate: $startDate
        endDate: $endDate
      ) {
        count
        results {
          id
          serviceName {
            nameLocalized
          }
          student {
            id
            name
            latin
          }
        }
      }
    }
    """
  end

  def list_student_service_with_score() do
    """
    query ListStudentServiceWithScore($subjectGroupingId: ID!, $serviceDetailIds: [ID!]!, $subjectGroupingDetailIds: [ID!]!, $monthsOfYearId: ID!) {
      listStudentServiceWithScore(
        subjectGroupingId: $subjectGroupingId
        serviceDetailIds: $serviceDetailIds
        subjectGroupingDetailIds: $subjectGroupingDetailIds
        monthsOfYearId: $monthsOfYearId
      ) {
        count
        hasNextPage
        results {
          id
          student {
            name
            latin
            s3ProfileUri
          }
          scores {
            id
            score
            monthsOfYearId
            subjectGroupingDetailId
          }
        }
      }
    }
    """
  end

  def list_subject_grouping_detail_id_by_subject_grouping_id() do
    """
    query ListSubjectGroupingDetailIdBySubjectGroupingId($subjectGroupingId: ID!) {
      listSubjectGroupingDetails(
        filter: {subjectGroupingId: {eq: $subjectGroupingId}}
        limit: 25
      ) {
        results {
          id
        }
      }
    }
    """
  end

  def list_student_service_with_attendance() do
    """
    query ListStudentServiceWithAttendance($timetableId: ID!, $filterDate: Date!) {
      listStudentServiceWithAttendance(
        timetableId: $timetableId
        filterDate: $filterDate
      ) {
        results {
          id
          student {
            id
            s3ProfileUri
            name
            latin
            localizedGender
          }
          attendance {
            id
            timetableId
            studentServiceId
            datetime
            isAbsent
            type
            lateTime
            note
            draftAt
            checked
          }
        }
      }
    }
    """
  end

  def update_related_student_attendance() do
    """
    mutation UpdateRelatedStudentAttendance($id: ID!, $input: UpdateRelatedStudentAttendanceInput!) {
      updateRelatedStudentAttendance(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
        }
      }
    }
    """
  end

  def read_student_attendance_with_generate() do
    """
    query ReadStudentAttendanceWithGenerate($startDate: Date!, $endDate: Date!, $timetableIds: [ID!]!, $studentServiceIds: [ID!]!) {
      readStudentAttendanceWithGenerate(
        startDate: $startDate
        endDate: $endDate
        timetableIds: $timetableIds
        studentServiceIds: $studentServiceIds
      ) {
        id
        timetableId
        studentServiceId
        datetime
        isAbsent
        type
        lateTime
        note
        attachments {
          id
          bucket
          key
          note
        }
        draftAt
        checked
        student {
          id
          s3ProfileUri
          name
          latin
          localizedGender
        }
        timetable {
          id
          subjectCalc
          timeRange
        }
      }
    }
    """
  end

  def batch_update_related_student_attendance() do
    """
    mutation BatchUpdateRelatedStudentAttendance($input: BatchUpdateRelatedStudentAttendanceInput!) {
      batchUpdateRelatedStudentAttendance(input: $input)
    }
    """
  end

  def list_student_service_with_attendance_to_verify() do
    """
    query ListStudentServiceWithAttendanceToVerify($timetableId: ID!, $filterDate: Date!) {
      listStudentServiceWithAttendance(
        timetableId: $timetableId
        filterDate: $filterDate
      ) {
        results {
          attendance {
            id
            isAbsent
            lateTime
            note
            studentServiceId
            timetableId
            type
            attachments {
              id
              bucket
              key
              note
            }
            checked
            datetime
            draftAt
          }
        }
      }
    }
    """
  end

  def list_student_service_with_attendance_report_test() do
    """
    query ListStudentServiceWithAttendanceReportTest($datamanager: DatamanagerInput, $startDate: Date, $endDate: Date) {
      listStudentServices(
        datamanager: $datamanager
        startDate: $startDate
        endDate: $endDate
      ) {
        count
        results {
          attendanceAbsent
          attendanceAbsentExcused
          attendanceLate
        }
      }
    }
    """
  end

  def list_building_rooms() do
    """
    query ListBuildingRooms($datamanager: DatamanagerInput) {
      listBuildingRooms(datamanager: $datamanager) {
        count
        results {
          id
          building
          floor
          roomNo
          seatCount
          insertedAt
        }
      }
    }
    """
  end

  def create_related_upsert_building_room() do
    """
    mutation CreateRelatedUpsertBuildingRoom($input: CreateRelatedUpsertBuildingRoomInput!) {
      createRelatedUpsertBuildingRoom(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          building
          floor
          roomNo
          buildingRoomSeats {
            id
            row
            column
            seatNo
          }
        }
      }
    }
    """
  end

  def edit_building_room() do
    """
    query EditBuildingRoom($id: ID!) {
      editBuildingRoom(id: $id) {
        id
        building
        floor
        roomNo
        buildingRoomSeats {
          id
          row
          column
          seatNo
        }
      }
    }
    """
  end

  def list_employees() do
    """
    query ListEmployees($datamanager: DatamanagerInput) {
      listEmployees(datamanager: $datamanager) {
        count
        results {
          id
          name
          latin
          localizedGender
          dob
          localizedType
          tel
          insertedAt
        }
      }
    }
    """
  end

  def create_upsert_employee() do
    """
    mutation CreateUpsertEmployee($input: CreateUpsertEmployeeInput!) {
      createUpsertEmployee(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          latin
          gender
          dob
          type
          tel
        }
      }
    }
    """
  end

  def edit_employee() do
    """
    query EditEmployee($id: ID!) {
      editEmployee(id: $id) {
        id
        name
        latin
        gender
        dob
        type
        tel
      }
    }
    """
  end

  def create_related_grade_score_template() do
    """
    mutation CreateRelatedGradeScoreTemplate($input: CreateRelatedGradeScoreTemplateInput!) {
      createRelatedGradeScoreTemplate(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
        }
      }
    }
    """
  end

  def list_grade_score_template() do
    """
    query ListGradeScoreTemplate($datamanager: DatamanagerInput) {
      listGradeScoreTemplates(datamanager: $datamanager) {
        count
        results {
          id
          subjectGroupingId
          subjectGrouping {
            studyYear {
              value
            }
          }
          name
          nameEn
          note
          insertedAt
        }
      }
    }
    """
  end

  def edit_grade_score_template() do
    """
    query EditGradeScoreTemplate($id: ID!) {
      editGradeScoreTemplate(id: $id) {
        id
        name
        nameEn
        note
        subjectGroupingId
        subjectGrouping {
          studyYearId
        }
        gradeScoreTemplateDetails {
          id
          monthsOfYearId
          type
          sortOrder
        }
      }
    }
    """
  end

  def update_related_grade_score_template() do
    """
    mutation UpdateRelatedGradeScoreTemplate($id: ID!, $input: UpdateRelatedGradeScoreTemplateInput!) {
      updateRelatedGradeScoreTemplate(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
        }
      }
    }
    """
  end

  def list_student_service_with_score_test() do
    """
    query ListStudentServiceWithScoreTest($subjectGroupingId: ID!, $serviceDetailIds: [ID!]!, $subjectGroupingDetailIds: [ID!]!, $monthsOfYearId: ID!) {
      listStudentServiceWithScore(
        subjectGroupingId: $subjectGroupingId
        serviceDetailIds: $serviceDetailIds
        subjectGroupingDetailIds: $subjectGroupingDetailIds
        monthsOfYearId: $monthsOfYearId
        withPreparation: true
      ) {
        count
        results {
          id
          newTotalScore
          newGpa
          newRank
          student {
            name
            latin
            s3ProfileUri
          }
          scores {
            id
            score
            maxScore
            fullSubjectCalc
          }
        }
      }
    }
    """
  end

  def batch_update_grade_score() do
    """
    mutation BatchUpdateGradeScore($id: ID!, $input: BatchUpdateGradeScoreInput!) {
      batchUpdateGradeScore(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
        }
      }
    }
    """
  end

  def export_score_monthly_certificate() do
    """
    query ExportScoreMonthlyCertificate($studyYearId: ID!, $serviceDetailIds: [ID!]!, $monthsOfYearId: ID!, $subjectGroupingId: ID!) {
      exportScoreMonthlyCertificate(
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        monthsOfYearId: $monthsOfYearId
        subjectGroupingId: $subjectGroupingId
      )
    }
    """
  end

  def export_score_monthly_transcript() do
    """
    query ExportScoreMonthlyTranscript($studyYearId: ID!, $serviceDetailIds: [ID!]!, $monthsOfYearId: ID!, $subjectGroupingId: ID!) {
      exportScoreMonthlyTranscript(
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        monthsOfYearId: $monthsOfYearId
        subjectGroupingId: $subjectGroupingId
      )
    }
    """
  end

  def export_score_monthly_ranking_table() do
    """
    query ExportScoreMonthlyRankingTable($subjectGroupingId: ID!, $studyYearId: ID!, $serviceDetailIds: [ID!]!, $monthsOfYearId: ID!, $format: ReportFormat) {
      exportScoreMonthlyRankingTable(
        subjectGroupingId: $subjectGroupingId
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        monthsOfYearId: $monthsOfYearId
        format: $format
        isActive: true
      )
    }
    """
  end

  def export_score_monthly_check_list() do
    """
    query ExportScoreMonthlyCheckList($subjectGroupingId: ID!, $studyYearId: ID!, $serviceDetailIds: [ID!]!, $monthsOfYearId: ID!) {
      exportScoreMonthlyCheckList(
        subjectGroupingId: $subjectGroupingId
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        monthsOfYearId: $monthsOfYearId
      )
    }
    """
  end

  def export_score_monthly_check_list_template() do
    """
    query ExportScoreMonthlyCheckListTemplate($subjectGroupingId: ID!, $studyYearId: ID!, $serviceDetailIds: [ID!]!, $monthsOfYearId: ID!) {
      exportScoreMonthlyCheckListTemplate(
        subjectGroupingId: $subjectGroupingId
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        monthsOfYearId: $monthsOfYearId
      )
    }
    """
  end

  def export_score_monthly_honor_list() do
    """
    query ExportScoreMonthlyHonorList($subjectGroupingId: ID!, $studyYearId: ID!, $serviceDetailIds: [ID!]!, $monthsOfYearId: ID!) {
      exportScoreMonthlyHonorList(
        subjectGroupingId: $subjectGroupingId
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        monthsOfYearId: $monthsOfYearId
      )
    }
    """
  end

  def export_score_semester_list() do
    """
    query ExportScoreSemesterList($gradeScoreTemplateId: ID!, $serviceDetailId: ID!, $subjectGroupingId: ID!) {
      exportScoreSemesterList(
        gradeScoreTemplateId: $gradeScoreTemplateId
        serviceDetailId: $serviceDetailId
        subjectGroupingId: $subjectGroupingId
      )
    }
    """
  end

  def export_score_semester_list_summary() do
    """
    query ExportScoreSemesterListSummary($gradeScoreTemplateId: ID!, $serviceDetailId: ID!, $subjectGroupingId: ID!, $format: ReportFormat) {
      exportScoreSemesterListSummary(
        gradeScoreTemplateId: $gradeScoreTemplateId
        serviceDetailId: $serviceDetailId
        subjectGroupingId: $subjectGroupingId
        format: $format
      )
    }
    """
  end

  def export_score_semester_certificate() do
    """
    query ExportScoreSemesterCertificate($gradeScoreTemplateId: ID!, $serviceDetailId: ID!, $subjectGroupingId: ID!) {
      exportScoreSemesterCertificate(
        gradeScoreTemplateId: $gradeScoreTemplateId
        serviceDetailId: $serviceDetailId
        subjectGroupingId: $subjectGroupingId
      )
    }
    """
  end

  def export_score_semester_certificate_formal() do
    """
    query ExportScoreSemesterCertificateFormal($gradeScoreTemplateId: ID!, $serviceDetailId: ID!, $subjectGroupingId: ID!) {
      exportScoreSemesterCertificateFormal(
        gradeScoreTemplateId: $gradeScoreTemplateId
        serviceDetailId: $serviceDetailId
        subjectGroupingId: $subjectGroupingId
      )
    }
    """
  end

  def export_score_semester_transcript() do
    """
    query ExportScoreSemesterTranscript($gradeScoreTemplateId: ID!, $serviceDetailId: ID!, $subjectGroupingId: ID!) {
      exportScoreSemesterTranscript(
        gradeScoreTemplateId: $gradeScoreTemplateId
        serviceDetailId: $serviceDetailId
        subjectGroupingId: $subjectGroupingId
      )
    }
    """
  end

  def export_score_semester_honor_list() do
    """
    query ExportScoreSemesterHonorList($gradeScoreTemplateId: ID!, $serviceDetailId: ID!, $subjectGroupingId: ID!) {
      exportScoreSemesterHonorList(
        gradeScoreTemplateId: $gradeScoreTemplateId
        serviceDetailId: $serviceDetailId
        subjectGroupingId: $subjectGroupingId
      )
    }
    """
  end

  def create_related_gpa_condition() do
    """
    mutation CreateRelatedGpaCondition($input: CreateRelatedGpaConditionInput!) {
      createRelatedGpaCondition(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
        }
      }
    }
    """
  end

  def list_gpa_condition() do
    """
    query ListGpaCondition($datamanager: DatamanagerInput) {
      listGpaConditions(datamanager: $datamanager) {
        count
        results {
          id
          name
          description
          passedGpa
          insertedAt
        }
      }
    }
    """
  end

  def edit_gpa_condition() do
    """
    query EditGpaCondition($id: ID!) {
      editGpaCondition(id: $id) {
        id
        name
        description
        passedGpa
        gpaConditionDetails {
          id
          startCondOp
          startCondValue
          endCondOp
          endCondValue
          gradeLevelId
        }
      }
    }
    """
  end

  def update_related_gpa_condition() do
    """
    mutation UpdateRelatedGpaCondition($id: ID!, $input: UpdateRelatedGpaConditionInput!) {
      updateRelatedGpaCondition(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
        }
      }
    }
    """
  end

  def create_related_subject_grouping() do
    """
    mutation CreateRelatedSubjectGrouping($input: CreateRelatedSubjectGroupingInput!) {
      createRelatedSubjectGrouping(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
        }
      }
    }
    """
  end

  def list_subject_grouping() do
    """
    query ListSubjectGrouping($datamanager: DatamanagerInput) {
      listSubjectGroupings(datamanager: $datamanager) {
        count
        results {
          id
          note
          gpa
          studyYearId
          studyYear {
            value
          }
          insertedAt
        }
      }
    }
    """
  end

  def edit_subject_grouping() do
    """
    query EditSubjectGrouping($id: ID!) {
      editSubjectGrouping(id: $id) {
        id
        studyYearId
        gpaConditionId
        gpa
        note
        subjectGroupingServiceDetails {
          id
          studyYearId
          serviceDetail {
            serviceId
          }
          serviceDetailId
        }
        subjectGroupingDetails {
          id
          subjectId
          scoreTypeId
          maxScore
          sortOrder
        }
      }
    }
    """
  end

  def update_related_subject_grouping() do
    """
    mutation UpdateRelatedSubjectGrouping($id: ID!, $input: UpdateRelatedSubjectGroupingInput!) {
      updateRelatedSubjectGrouping(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
        }
      }
    }
    """
  end

  def list_cms_blogs() do
    """
    query ListCmsBlogs($datamanager: DatamanagerInput) {
      listCmsBlogs(datamanager: $datamanager) {
        count
        results {
          id
          title
          slug
          thumbnail {
            uri
          }
          compartmentLocalized
          categoryLocalized
          durationLocalized
          authorName
          authorPicture
          authorEmailOrPhone
          insertedAt
        }
      }
    }
    """
  end

  def create_related_upsert_cms_blog() do
    """
    mutation CreateRelatedUpsertCmsBlog($input: CreateRelatedUpsertCmsBlogInput!) {
      createRelatedUpsertCmsBlog(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          title
          slug
          compartment
          category
          markdown
          thumbnails {
            id
            bucket
            key
            name
            namespace
            uri
          }
          attachments {
            id
            bucket
            key
            name
            namespace
            uri
          }
        }
      }
    }
    """
  end

  def edit_cms_blog() do
    """
    query EditCmsBlog($id: ID!) {
      editCmsBlog(id: $id) {
        id
        title
        slug
        compartment
        category
        markdown
        thumbnails {
          id
          bucket
          key
          name
          namespace
          uri
        }
        attachments {
          id
          bucket
          key
          name
          namespace
          uri
        }
      }
    }
    """
  end

  def list_cms_pages() do
    """
    query ListCmsPages($datamanager: DatamanagerInput) {
      listCmsPages(datamanager: $datamanager) {
        count
        results {
          id
          title
          slug
          markdown
          insertedAt
        }
      }
    }
    """
  end

  def create_upsert_cms_page() do
    """
    mutation CreateUpsertCmsPage($input: CreateUpsertCmsPageInput!) {
      createUpsertCmsPage(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          title
          slug
          markdown
        }
      }
    }
    """
  end

  def edit_cms_page() do
    """
    query EditCmsPage($id: ID!) {
      editCmsPage(id: $id) {
        id
        title
        slug
        markdown
      }
    }
    """
  end

  def list_parents() do
    """
    query ListParents($datamanager: DatamanagerInput) {
      listParents(datamanager: $datamanager) {
        count
        results {
          id
          name
          latin
          job
          tel
          localizedType
          localizedJob
          insertedAt
        }
      }
    }
    """
  end

  def create_upsert_parent() do
    """
    mutation CreateUpsertParent($input: CreateUpsertParentInput!) {
      createUpsertParent(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          latin
          type
          job
          tel
        }
      }
    }
    """
  end

  def edit_parent() do
    """
    query EditParent($id: ID!) {
      editParent(id: $id) {
        id
        name
        latin
        type
        job
        tel
      }
    }
    """
  end

  def export_bio_check_list_data() do
    """
    query ExportBioCheckListData($studyYearId: ID!, $serviceDetailIds: [ID!]!, $studentServiceIds: [ID!]!) {
      exportBioCheckListData(
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        studentServiceIds: $studentServiceIds
      ) {
        id
        studyYear {
          nameKm
          nameEn
        }
        serviceName {
          nameKm
          nameEn
        }
        printAt
        studentServices {
          id
          student {
            id
            name
            latin
            genderValue
            dob
            s3ProfileUri
            pobAddress {
              address
            }
            currentAddress {
              address
            }
            father {
              name
              tel
            }
            mother {
              name
              tel
            }
          }
        }
      }
    }
    """
  end

  def export_certificate_of_education_data() do
    """
    query ExportCertificateOfEducationData($studyYearId: ID!, $serviceDetailIds: [ID!]!, $studentServiceIds: [ID!]!) {
      exportCertificateOfEducationData(
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        studentServiceIds: $studentServiceIds
      ) {
        printAt
        nameKm
        nameEn
        studentServices {
          id
          serviceName {
            nameKm
            nameEn
          }
          student {
            id
            name
            latin
            i18nGender {
              nameKm
              nameEn
            }
            dob
            s3ProfileUri
            pobAddress {
              village {
                nameKm
                nameEn
              }
              commune {
                nameKm
                nameEn
              }
              district {
                nameKm
                nameEn
              }
              province {
                nameKm
                nameEn
              }
            }
            currentAddress {
              village {
                nameKm
                nameEn
              }
              commune {
                nameKm
                nameEn
              }
              district {
                nameKm
                nameEn
              }
              province {
                nameKm
                nameEn
              }
            }
            father {
              name
              latin
              i18nJob {
                nameKm
                nameEn
              }
              job
              tel
            }
            mother {
              name
              latin
              i18nJob {
                nameKm
                nameEn
              }
              tel
            }
          }
        }
      }
    }
    """
  end

  def export_new_student_info_data() do
    """
    query ExportNewStudentInfoData($studyYearId: ID!, $studentIds: [ID!]!, $serviceDetailIds: [ID!]!) {
      exportNewStudentInfoData(
        studyYearId: $studyYearId
        studentIds: $studentIds
        serviceDetailIds: $serviceDetailIds
      ) {
        nameKm
        students {
          id
          name
          latin
          dob
          i18nGender {
            nameKm
          }
          tel
          s3ProfileUri
          pobAddress {
            villageNameKm
            communeNameKm
            districtNameKm
            provinceNameKm
          }
          currentAddress {
            villageNameKm
            communeNameKm
            districtNameKm
            provinceNameKm
          }
          fulltimeServices {
            serviceNameKm
          }
          additionalServices {
            serviceNameKm
          }
          father {
            name
            i18nJob {
              nameKm
            }
            tel
          }
          mother {
            name
            i18nJob {
              nameKm
            }
            tel
          }
        }
      }
    }
    """
  end

  def export_new_student_list_data() do
    """
    query ExportNewStudentListData($studentServiceIds: [ID!]!, $serviceDetailIds: [ID!]!) {
      exportNewStudentListData(
        studentServiceIds: $studentServiceIds
        serviceDetailIds: $serviceDetailIds
        sort: [{field: STUDENT_NAME, order: ASC}]
      ) {
        id
        serviceName {
          nameKm
        }
        studyYear {
          nameKm
        }
        student {
          bookId
          name
          latin
          i18nGender {
            nameKm
          }
          dob
          pobAddress {
            address
          }
          currentAddress {
            address
          }
          father {
            name
            tel
          }
          mother {
            name
            tel
          }
        }
      }
    }
    """
  end

  def export_student_card54x85mm_data() do
    """
    query ExportStudentCard54x85mmData($studyYearId: ID!, $studentIds: [ID!]!, $serviceDetailIds: [ID!]!) {
      exportStudentCardFiveFourByEightyFiveMmData(
        studyYearId: $studyYearId
        studentIds: $studentIds
        serviceDetailIds: $serviceDetailIds
      ) {
        nameKm
        students {
          id
          name
          latin
          dob
          i18nGender {
            nameKm
          }
          s3ProfileUri
          fulltimeServices {
            serviceNameKm
          }
          additionalServices {
            serviceNameKm
          }
          parents {
            tel
          }
        }
      }
    }
    """
  end

  def export_student_card66x97mm_data() do
    """
    query ExportStudentCard66x97mmData($studyYearId: ID!, $studentIds: [ID!]!, $serviceDetailIds: [ID!]!) {
      exportStudentCardSixSixByNineSevenMmData(
        studyYearId: $studyYearId
        studentIds: $studentIds
        serviceDetailIds: $serviceDetailIds
      ) {
        nameKm
        students {
          id
          name
          latin
          dob
          i18nGender {
            nameKm
          }
          s3ProfileUri
          fulltimeServices {
            serviceNameKm
          }
          additionalServices {
            serviceNameKm
          }
          parents {
            tel
          }
        }
      }
    }
    """
  end

  def export_student_profile_data() do
    """
    query ExportStudentProfileData($serviceDetailIds: [ID!]!, $studentServiceIds: [ID!]!) {
      exportStudentProfileData(
        serviceDetailIds: $serviceDetailIds
        studentServiceIds: $studentServiceIds
      ) {
        id
        student {
          name
          s3ProfileUri
        }
      }
    }
    """
  end

  def list_service_name_by_service_detail_ids() do
    """
    query ListServiceNameByServiceDetailIds($serviceDetailIds: [ID!]!) {
      listServiceDetails(filter: {id: {in: $serviceDetailIds}}) {
        results {
          serviceNameCalc
        }
      }
    }
    """
  end

  def score_monthly_certificate_data() do
    """
    query ScoreMonthlyCertificateData($studyYearId: ID!, $serviceDetailIds: [ID!]!, $monthsOfYearId: ID!, $subjectGroupingId: ID!) {
      scoreMonthlyCertificateData(
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        monthsOfYearId: $monthsOfYearId
        subjectGroupingId: $subjectGroupingId
      ) {
        printAt
        nameKm
        nameEn
        monthsOfYear {
          nameKm
          nameEn
        }
        studentServiceCount
        studentServiceFemaleCount
        studentServices(sort: [{field: NEW_GPA, order: DESC}]) {
          id
          serviceName {
            kmValue
            enValue
          }
          newTotalScore
          newGpa
          newRank
          gradeLevelNameKm
          gradeLevelNameEn
          student {
            id
            name
            latin
            i18nGender {
              nameKm
              nameEn
            }
            dob
            s3ProfileUri
          }
        }
      }
    }
    """
  end

  def score_monthly_check_list_data() do
    """
    query ScoreMonthlyCheckListData($subjectGroupingId: ID!, $studyYearId: ID!, $serviceDetailIds: [ID!]!, $monthsOfYearId: ID!) {
      scoreMonthlyCheckListData(
        subjectGroupingId: $subjectGroupingId
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        monthsOfYearId: $monthsOfYearId
        withPreparation: true
      ) {
        printAt
        nameKm
        nameEn
        monthsOfYear {
          nameKm
          nameEn
        }
        serviceDetails {
          serviceName {
            nameKm
            nameEn
          }
          subjectGroupingDetails {
            subject {
              nameKm
              nameEn
            }
          }
          studentServices(sort: [{field: NEW_GPA, order: DESC}]) {
            newTotalScore
            newGpa
            newRank
            gradeLevelNameKm
            scores {
              score
            }
            student {
              id
              name
              latin
              i18nGender {
                nameKm
              }
              dob
              s3ProfileUri
            }
          }
        }
      }
    }
    """
  end

  def score_monthly_check_list_template_data() do
    """
    query ScoreMonthlyCheckListTemplateData($subjectGroupingId: ID!, $studyYearId: ID!, $serviceDetailIds: [ID!]!, $monthsOfYearId: ID!) {
      scoreMonthlyCheckListTemplateData(
        subjectGroupingId: $subjectGroupingId
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        monthsOfYearId: $monthsOfYearId
      ) {
        nameKm
        nameEn
        monthsOfYear {
          nameKm
          nameEn
        }
        serviceDetails {
          serviceName {
            nameKm
            nameEn
          }
          subjectGroupingDetails {
            subject {
              nameKm
              nameEn
            }
          }
          studentServices {
            student {
              id
              name
              latin
              i18nGender {
                nameKm
              }
              dob
              s3ProfileUri
            }
          }
        }
      }
    }
    """
  end

  def score_monthly_honor_list_data() do
    """
    query ScoreMonthlyHonorListData($subjectGroupingId: ID!, $studyYearId: ID!, $serviceDetailIds: [ID!]!, $monthsOfYearId: ID!) {
      scoreMonthlyHonorListData(
        subjectGroupingId: $subjectGroupingId
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        monthsOfYearId: $monthsOfYearId
      ) {
        printAt
        nameKm
        nameEn
        monthsOfYear {
          nameKm
          nameEn
        }
        serviceDetails {
          serviceName {
            nameKm
            nameEn
          }
          studentServices(sort: [{field: NEW_GPA, order: DESC}]) {
            newTotalScore
            newRank
            student {
              id
              name
              latin
              s3ProfileUri
            }
          }
        }
      }
    }
    """
  end

  def score_monthly_ranking_table_data() do
    """
    query ScoreMonthlyRankingTableData($studyYearId: ID!, $serviceDetailIds: [ID!]!, $monthsOfYearId: ID!, $subjectGroupingId: ID!) {
      scoreMonthlyRankingTableData(
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        monthsOfYearId: $monthsOfYearId
        subjectGroupingId: $subjectGroupingId
      ) {
        printAt
        nameLocalized
        monthsOfYear {
          nameLocalized
        }
        serviceDetails {
          studentServiceCount
          studentServiceFemaleCount
          studentServicePassedGpaCount
          studentServicePassedGpaFemaleCount
          studentServiceFailedGpaCount
          studentServiceFailedGpaFemaleCount
          studentServiceDropOutCount
          studentServiceDropOutFemaleCount
          serviceName {
            nameLocalized
          }
          studentServices(sort: [{field: NEW_GPA, order: DESC}]) {
            id
            serviceName {
              nameLocalized
            }
            newTotalScore
            newGpa
            newRank
            gradeLevelName
            student {
              id
              name
              latin
              i18nGender {
                nameLocalized
              }
            }
          }
        }
      }
    }
    """
  end

  def score_monthly_transcript_data() do
    """
    query ScoreMonthlyTranscriptData($studyYearId: ID!, $serviceDetailIds: [ID!]!, $monthsOfYearId: ID!, $subjectGroupingId: ID!) {
      scoreMonthlyTranscriptData(
        studyYearId: $studyYearId
        serviceDetailIds: $serviceDetailIds
        monthsOfYearId: $monthsOfYearId
        subjectGroupingId: $subjectGroupingId
      ) {
        printAt
        nameKm
        nameEn
        monthsOfYear {
          nameKm
          nameEn
        }
        studentServiceCount
        studentServiceFemaleCount
        studentServices(sort: [{field: NEW_GPA, order: DESC}]) {
          id
          serviceName {
            kmValue
            enValue
          }
          newTotalScore
          newGpa
          newRank
          gradeLevelNameKm
          gradeLevelNameEn
          student {
            id
            name
            latin
            i18nGender {
              nameKm
              nameEn
            }
            dob
            s3ProfileUri
          }
          scores {
            id
            subjectGroupingDetail {
              subjectNameKm
              subjectNameEn
            }
            rank
            score
            maxScore
            gradeLevelNameKm
            gradeLevelNameEn
          }
        }
      }
    }
    """
  end

  def score_semester_certificate_data() do
    """
    query ScoreSemesterCertificateData($subjectGroupingId: ID!, $serviceDetailId: ID!, $gradeScoreTemplateId: ID!) {
      scoreSemesterCertificateData(
        serviceDetailId: $serviceDetailId
        gradeScoreTemplateId: $gradeScoreTemplateId
        subjectGroupingId: $subjectGroupingId
        withPreparation: true
      ) {
        name
        nameEn
        studyYearNameKm
        studyYearNameEn
        serviceDetail {
          serviceNameKm
          serviceNameEn
        }
        studentServiceCount
        studentServiceFemaleCount
        printAt
        studentServices(sort: {field: ANNUAL_AVG_GPA, order: DESC}) {
          id
          student {
            name
            latin
            dob
            i18nGender {
              nameKm
              nameEn
            }
            s3ProfileUri
          }
          annualAvgGpa
          annualRank
          annualGradeLevelNameKm
          annualGradeLevelNameEn
        }
      }
    }
    """
  end

  def score_semester_certificate_formal_data() do
    """
    query ScoreSemesterCertificateFormalData($subjectGroupingId: ID!, $serviceDetailId: ID!, $gradeScoreTemplateId: ID!) {
      scoreSemesterCertificateFormalData(
        serviceDetailId: $serviceDetailId
        gradeScoreTemplateId: $gradeScoreTemplateId
        subjectGroupingId: $subjectGroupingId
        withPreparation: true
      ) {
        name
        nameEn
        studyYearNameKm
        studyYearNameEn
        serviceDetail {
          serviceNameKm
          serviceNameEn
        }
        studentServiceCount
        studentServiceFemaleCount
        printAt
        studentServices(sort: {field: ANNUAL_AVG_GPA, order: DESC}) {
          id
          student {
            name
            latin
            dob
            i18nGender {
              nameKm
              nameEn
            }
            s3ProfileUri
          }
          annualAvgGpa
          annualRank
          annualGradeLevelNameKm
          annualGradeLevelNameEn
        }
      }
    }
    """
  end

  def score_semester_honor_list_data() do
    """
    query ScoreSemesterHonorListData($serviceDetailId: ID!, $gradeScoreTemplateId: ID!, $subjectGroupingId: ID!) {
      scoreSemesterHonorListData(
        serviceDetailId: $serviceDetailId
        gradeScoreTemplateId: $gradeScoreTemplateId
        subjectGroupingId: $subjectGroupingId
        withPreparation: true
      ) {
        name
        nameEn
        studyYearNameKm
        studyYearNameEn
        serviceDetail {
          serviceNameKm
          serviceNameEn
        }
        printAt
        studentServices(sort: {field: ANNUAL_AVG_GPA, order: DESC}) {
          id
          student {
            name
            latin
            dob
            s3ProfileUri
          }
          annualRank
        }
      }
    }
    """
  end

  def score_semester_list_data() do
    """
    query ScoreSemesterListData($serviceDetailId: ID!, $gradeScoreTemplateId: ID!, $subjectGroupingId: ID!) {
      scoreSemesterListData(
        serviceDetailId: $serviceDetailId
        gradeScoreTemplateId: $gradeScoreTemplateId
        subjectGroupingId: $subjectGroupingId
        withPreparation: true
      ) {
        name
        isAnnual
        studyYearNameKm
        serviceDetail {
          serviceNameKm
        }
        studentServiceCount
        studentServiceFemaleCount
        studentServicePassedGpaCount
        studentServicePassedGpaFemaleCount
        studentServiceFailedGpaCount
        studentServiceFailedGpaFemaleCount
        studentServiceDropOutCount
        studentServiceDropOutFemaleCount
        printAt
        subjectHeaders {
          subjectNameKm
        }
        monthlyHeaders {
          monthsOfYearNameKm
        }
        studentServices(sort: {field: STUDENT_NAME, order: ASC}) {
          id
          semesterGradeScores {
            rank
            score
          }
          student {
            name
            i18nGender {
              nameKm
            }
          }
          monthlyStudentServiceScoreTemplateDetails {
            gpa
          }
          annualAvgGpa
          annualRank
          annualGradeLevelName(language: KM)
          monthlyAvgGpa
          monthlyRank
          totalSemesterScore
          semesterGpa
          semesterRank
        }
      }
    }
    """
  end

  def score_semester_list_summary_data() do
    """
    query ScoreSemesterListSummaryData($serviceDetailId: ID!, $gradeScoreTemplateId: ID!, $subjectGroupingId: ID!) {
      scoreSemesterListSummaryData(
        serviceDetailId: $serviceDetailId
        gradeScoreTemplateId: $gradeScoreTemplateId
        subjectGroupingId: $subjectGroupingId
        withPreparation: true
      ) {
        name
        isAnnual
        studyYearNameKm
        serviceDetail {
          serviceNameKm
        }
        studentServiceCount
        studentServiceFemaleCount
        studentServicePassedGpaCount
        studentServicePassedGpaFemaleCount
        studentServiceFailedGpaCount
        studentServiceFailedGpaFemaleCount
        studentServiceDropOutCount
        studentServiceDropOutFemaleCount
        printAt
        studentServices(sort: {field: ANNUAL_AVG_GPA, order: DESC}) {
          id
          student {
            name
            i18nGender {
              nameKm
            }
          }
          annualAvgGpa
          annualRank
          monthlyAvgGpa
          semesterGpa
          annualGradeLevelName(language: KM)
        }
      }
    }
    """
  end

  def score_semester_transcript_data() do
    """
    query ScoreSemesterTranscriptData($serviceDetailId: ID!, $gradeScoreTemplateId: ID!, $subjectGroupingId: ID!) {
      scoreSemesterTranscriptData(
        serviceDetailId: $serviceDetailId
        gradeScoreTemplateId: $gradeScoreTemplateId
        subjectGroupingId: $subjectGroupingId
        withPreparation: true
      ) {
        isAnnual
        name
        nameEn
        studyYearNameKm
        studyYearNameEn
        serviceDetail {
          serviceNameKm
          serviceNameEn
        }
        studentServiceCount
        studentServiceFemaleCount
        printAt
        studentServices(sort: {field: ANNUAL_AVG_GPA, order: DESC}) {
          id
          student {
            name
            latin
            dob
            i18nGender {
              nameKm
              nameEn
            }
            s3ProfileUri
          }
          annualAvgGpa
          annualRank
          annualGradeLevelNameKm
          annualGradeLevelNameEn
          semesterGpa
          monthlyAvgGpa
        }
      }
    }
    """
  end

  def shared_semester_score_preparation() do
    """
    query SharedSemesterScorePreparation($serviceDetailId: ID!, $gradeScoreTemplateId: ID!, $subjectGroupingId: ID!) {
      scoreSemesterListData(
        serviceDetailId: $serviceDetailId
        gradeScoreTemplateId: $gradeScoreTemplateId
        subjectGroupingId: $subjectGroupingId
      ) {
        studentServices {
          id
          semesterStudentServiceScoreTemplateDetails {
            scores {
              id
              studentServiceId
              monthsOfYearId
              subjectGroupingDetailId
              score
            }
          }
        }
      }
    }
    """
  end

  def score_template_preparation_data() do
    """
    query ScoreTemplatePreparationData($serviceDetailId: ID!, $gradeScoreTemplateId: ID!, $subjectGroupingId: ID!) {
      scoreTemplatePreparationData(
        serviceDetailId: $serviceDetailId
        gradeScoreTemplateId: $gradeScoreTemplateId
        subjectGroupingId: $subjectGroupingId
      ) {
        studentServices {
          id
          scoreMonthTemplates {
            id
          }
          studentServiceScoreTemplateDetails {
            id
            studentServiceId
            gradeScoreTemplateDetailId
          }
        }
      }
    }
    """
  end

  def create_upsert_current_study_year() do
    """
    mutation CreateUpsertCurrentStudyYear($input: CreateUpsertCurrentStudyYearInput!) {
      createUpsertCurrentStudyYear(input: $input) {
        errors {
          fields
          message
        }
        result {
          id
          studyYearId
        }
      }
    }
    """
  end

  def edit_current_study_year() do
    """
    query EditCurrentStudyYear {
      readOneCurrentStudyYear {
        id
        studyYearId
      }
    }
    """
  end

  def list_versions() do
    """
    query ListVersions($datamanager: DatamanagerInput) {
      listVersions(datamanager: $datamanager) {
        count
        results {
          id
          draft
          localizedPlatform
          appName
          version
          released
          insertedAt
        }
      }
    }
    """
  end

  def create_upsert_version() do
    """
    mutation CreateUpsertVersion($input: CreateUpsertVersionInput!) {
      createUpsertVersion(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          draft
          platform
          appName
          version
          released
          changes
        }
      }
    }
    """
  end

  def edit_version() do
    """
    query EditVersion($id: ID!) {
      editVersion(id: $id) {
        id
        draft
        platform
        appName
        version
        released
        changes
      }
    }
    """
  end

  def list_communes() do
    """
    query ListCommunes($datamanager: DatamanagerInput) {
      listCommunes(datamanager: $datamanager) {
        count
        results {
          id
          value
          district {
            value
          }
          insertedAt
        }
      }
    }
    """
  end

  def create_related_commune() do
    """
    mutation CreateRelatedCommune($input: CreateRelatedCommuneInput!) {
      createRelatedCommune(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          districtId
          communes {
            id
            name
            language
            districtId
          }
        }
      }
    }
    """
  end

  def edit_commune() do
    """
    query EditCommune($id: ID!) {
      editCommune(id: $id) {
        id
        name
        language
        districtId
        communes {
          id
          districtId
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_commune() do
    """
    mutation UpdateRelatedCommune($id: ID!, $input: UpdateRelatedCommuneInput!) {
      updateRelatedCommune(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          districtId
          communes {
            id
            name
            language
            districtId
          }
        }
      }
    }
    """
  end

  def list_districts() do
    """
    query ListDistricts($datamanager: DatamanagerInput) {
      listDistricts(datamanager: $datamanager) {
        count
        results {
          id
          value
          province {
            value
          }
          insertedAt
        }
      }
    }
    """
  end

  def create_related_district() do
    """
    mutation CreateRelatedDistrict($input: CreateRelatedDistrictInput!) {
      createRelatedDistrict(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          provinceId
          districts {
            id
            name
            language
            provinceId
          }
        }
      }
    }
    """
  end

  def edit_district() do
    """
    query EditDistrict($id: ID!) {
      editDistrict(id: $id) {
        id
        name
        language
        provinceId
        districts {
          id
          provinceId
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_district() do
    """
    mutation UpdateRelatedDistrict($id: ID!, $input: UpdateRelatedDistrictInput!) {
      updateRelatedDistrict(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          provinceId
          districts {
            id
            name
            language
            provinceId
          }
        }
      }
    }
    """
  end

  def list_provinces() do
    """
    query ListProvinces($datamanager: DatamanagerInput) {
      listProvinces(datamanager: $datamanager) {
        count
        results {
          id
          value
          insertedAt
        }
      }
    }
    """
  end

  def create_related_province() do
    """
    mutation CreateRelatedProvince($input: CreateRelatedProvinceInput!) {
      createRelatedProvince(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          provinces {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def edit_province() do
    """
    query EditProvince($id: ID!) {
      editProvince(id: $id) {
        id
        name
        language
        provinces {
          id
          name
          language
        }
      }
    }
    """
  end

  def update_related_province() do
    """
    mutation UpdateRelatedProvince($id: ID!, $input: UpdateRelatedProvinceInput!) {
      updateRelatedProvince(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          provinces {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def list_villages() do
    """
    query ListVillages($datamanager: DatamanagerInput) {
      listVillages(datamanager: $datamanager) {
        count
        results {
          id
          value
          commune {
            value
          }
          insertedAt
        }
      }
    }
    """
  end

  def create_related_village() do
    """
    mutation CreateRelatedVillage($input: CreateRelatedVillageInput!) {
      createRelatedVillage(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          communeId
          villages {
            id
            name
            language
            communeId
          }
        }
      }
    }
    """
  end

  def edit_village() do
    """
    query EditVillage($id: ID!) {
      editVillage(id: $id) {
        id
        name
        language
        communeId
        villages {
          id
          communeId
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_village() do
    """
    mutation UpdateRelatedVillage($id: ID!, $input: UpdateRelatedVillageInput!) {
      updateRelatedVillage(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          communeId
          villages {
            id
            name
            language
            communeId
          }
        }
      }
    }
    """
  end

  def list_currencies() do
    """
    query ListCurrencies($datamanager: DatamanagerInput) {
      listCurrencies(datamanager: $datamanager) {
        count
        results {
          id
          symbol
          flag
        }
      }
    }
    """
  end

  def create_upsert_currency() do
    """
    mutation CreateUpsertCurrency($input: CreateUpsertCurrencyInput!) {
      createUpsertCurrency(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          symbol
          flag
        }
      }
    }
    """
  end

  def edit_currency() do
    """
    query EditCurrency($id: ID!) {
      editCurrency(id: $id) {
        id
        symbol
        flag
      }
    }
    """
  end

  def list_currency_bases() do
    """
    query ListCurrencyBases($datamanager: DatamanagerInput) {
      listCurrencyBases(datamanager: $datamanager) {
        count
        results {
          id
          currency {
            symbol
            flag
          }
        }
      }
    }
    """
  end

  def create_upsert_currency_base() do
    """
    mutation CreateUpsertCurrencyBase($input: CreateUpsertCurrencyBaseInput!) {
      createUpsertCurrencyBase(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          currencyId
          currencyRates {
            id
            currencyId
            rate
          }
        }
      }
    }
    """
  end

  def edit_currency_base() do
    """
    query EditCurrencyBase($id: ID!) {
      editCurrencyBase(id: $id) {
        id
        currencyId
        currencyRates {
          id
          currencyId
          rate
        }
      }
    }
    """
  end

  def list_discounts() do
    """
    query ListDiscounts($datamanager: DatamanagerInput) {
      listDiscounts(datamanager: $datamanager) {
        count
        results {
          id
          valueCalc
          description
          startsAt
          expiresAt
          limitUsageCalc
        }
      }
    }
    """
  end

  def create_related_upsert_discount() do
    """
    mutation CreateRelatedUpsertDiscount($input: CreateRelatedUpsertDiscountInput!) {
      createRelatedUpsertDiscount(input: $input) {
        errors {
          fields
          message
        }
        result {
          id
          startsAt
          expiresAt
          value
          description
          studentServiceDiscounts {
            id
            studentServiceId
          }
        }
      }
    }
    """
  end

  def edit_discount() do
    """
    query EditDiscount($id: ID) {
      editDiscount(id: $id) {
        id
        startsAt
        expiresAt
        value
        description
        studentServiceDiscounts {
          id
          studentServiceId
        }
      }
    }
    """
  end

  def list_days_of_weeks() do
    """
    query ListDaysOfWeeks($datamanager: DatamanagerInput) {
      listDaysOfWeeks(datamanager: $datamanager) {
        count
        results {
          id
          value
          insertedAt
          sortOrder
        }
      }
    }
    """
  end

  def create_related_days_of_weeks() do
    """
    mutation CreateRelatedDaysOfWeeks($input: CreateRelatedDaysOfWeekInput!) {
      createRelatedDaysOfWeek(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          daysOfWeeks {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def edit_days_of_week() do
    """
    query EditDaysOfWeek($id: ID!) {
      editDaysOfWeek(id: $id) {
        id
        name
        language
        daysOfWeeks {
          id
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_days_of_weeks() do
    """
    mutation UpdateRelatedDaysOfWeeks($id: ID!, $input: UpdateRelatedDaysOfWeekInput!) {
      updateRelatedDaysOfWeek(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          daysOfWeeks {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def list_drop_reasons() do
    """
    query ListDropReasons($datamanager: DatamanagerInput) {
      listDropReasons(datamanager: $datamanager) {
        count
        results {
          id
          value
          insertedAt
        }
      }
    }
    """
  end

  def create_related_drop_reason() do
    """
    mutation CreateRelatedDropReason($input: CreateRelatedDropReasonInput!) {
      createRelatedDropReason(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          dropReasons {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def edit_drop_reason() do
    """
    query EditDropReason($id: ID!) {
      editDropReason(id: $id) {
        id
        name
        language
        dropReasons {
          id
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_drop_reason() do
    """
    mutation UpdateRelatedDropReason($id: ID!, $input: UpdateRelatedDropReasonInput!) {
      updateRelatedDropReason(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          dropReasons {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def list_grade_levels() do
    """
    query ListGradeLevels($datamanager: DatamanagerInput) {
      listGradeLevels(datamanager: $datamanager) {
        count
        results {
          id
          value
          insertedAt
          sortOrder
        }
      }
    }
    """
  end

  def create_related_grade_level() do
    """
    mutation CreateRelatedGradeLevel($input: CreateRelatedGradeLevelInput!) {
      createRelatedGradeLevel(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          gradeLevels {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def edit_grade_level() do
    """
    query EditGradeLevel($id: ID!) {
      editGradeLevel(id: $id) {
        id
        name
        language
        gradeLevels {
          id
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_grade_level() do
    """
    mutation UpdateRelatedGradeLevel($id: ID!, $input: UpdateRelatedGradeLevelInput!) {
      updateRelatedGradeLevel(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          gradeLevels {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def list_months_of_years() do
    """
    query ListMonthsOfYears($datamanager: DatamanagerInput) {
      listMonthsOfYears(datamanager: $datamanager) {
        count
        results {
          id
          value
          insertedAt
          sortOrder
        }
      }
    }
    """
  end

  def create_related_months_of_year() do
    """
    mutation CreateRelatedMonthsOfYear($input: CreateRelatedMonthsOfYearInput!) {
      createRelatedMonthsOfYear(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          monthsOfYears {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def edit_months_of_year() do
    """
    query EditMonthsOfYear($id: ID!) {
      editMonthsOfYear(id: $id) {
        id
        name
        language
        monthsOfYears {
          id
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_months_of_year() do
    """
    mutation UpdateRelatedMonthsOfYear($id: ID!, $input: UpdateRelatedMonthsOfYearInput!) {
      updateRelatedMonthsOfYear(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          monthsOfYears {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def list_register_reasons() do
    """
    query ListRegisterReasons($datamanager: DatamanagerInput) {
      listRegisterReasons(datamanager: $datamanager) {
        count
        results {
          id
          value
          insertedAt
        }
      }
    }
    """
  end

  def create_related_register_reason() do
    """
    mutation CreateRelatedRegisterReason($input: CreateRelatedRegisterReasonInput!) {
      createRelatedRegisterReason(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          registerReasons {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def edit_register_reason() do
    """
    query EditRegisterReason($id: ID!) {
      editRegisterReason(id: $id) {
        id
        name
        language
        registerReasons {
          id
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_register_reason() do
    """
    mutation UpdateRelatedRegisterReason($id: ID!, $input: UpdateRelatedRegisterReasonInput!) {
      updateRelatedRegisterReason(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          registerReasons {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def list_relatives() do
    """
    query ListRelatives($datamanager: DatamanagerInput) {
      listRelatives(datamanager: $datamanager) {
        count
        results {
          id
          value
          insertedAt
          sortOrder
        }
      }
    }
    """
  end

  def create_related_relative() do
    """
    mutation CreateRelatedRelative($input: CreateRelatedRelativeInput!) {
      createRelatedRelative(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          relatives {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def edit_relative() do
    """
    query EditRelative($id: ID!) {
      editRelative(id: $id) {
        id
        name
        language
        relatives {
          id
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_relative() do
    """
    mutation UpdateRelatedRelative($id: ID!, $input: UpdateRelatedRelativeInput!) {
      updateRelatedRelative(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          relatives {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def list_score_types() do
    """
    query ListScoreTypes($datamanager: DatamanagerInput) {
      listScoreTypes(datamanager: $datamanager) {
        count
        results {
          id
          value
          insertedAt
          sortOrder
        }
      }
    }
    """
  end

  def create_related_score_type() do
    """
    mutation CreateRelatedScoreType($input: CreateRelatedScoreTypeInput!) {
      createRelatedScoreType(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          scoreTypes {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def edit_score_type() do
    """
    query EditScoreType($id: ID!) {
      editScoreType(id: $id) {
        id
        name
        language
        scoreTypes {
          id
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_score_type() do
    """
    mutation UpdateRelatedScoreType($id: ID!, $input: UpdateRelatedScoreTypeInput!) {
      updateRelatedScoreType(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          scoreTypes {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def list_study_years() do
    """
    query ListStudyYears($datamanager: DatamanagerInput) {
      listStudyYears(datamanager: $datamanager) {
        count
        results {
          id
          beginsAt
          endsAt
          value
          insertedAt
          sortOrder
        }
      }
    }
    """
  end

  def list_study_years_dropdown() do
    """
    query ListStudyYearsDropdown($datamanager: DatamanagerInput) {
      listStudyYears(datamanager: $datamanager) {
        count
        results {
          id
          value
        }
      }
    }
    """
  end

  def create_related_study_year() do
    """
    mutation CreateRelatedStudyYear($input: CreateRelatedStudyYearInput!) {
      createRelatedStudyYear(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          beginsAt
          endsAt
          studyYears {
            id
            name
            language
            beginsAt
            endsAt
          }
        }
      }
    }
    """
  end

  def edit_study_year() do
    """
    query EditStudyYear($id: ID!) {
      editStudyYear(id: $id) {
        id
        name
        language
        beginsAt
        endsAt
        studyYears {
          id
          name
          language
          languageValue
          beginsAt
          endsAt
        }
      }
    }
    """
  end

  def update_related_study_year() do
    """
    mutation UpdateRelatedStudyYear($id: ID!, $input: UpdateRelatedStudyYearInput!) {
      updateRelatedStudyYear(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          beginsAt
          endsAt
          studyYears {
            id
            name
            language
            beginsAt
            endsAt
          }
        }
      }
    }
    """
  end

  def list_subjects() do
    """
    query ListSubjects($datamanager: DatamanagerInput) {
      listSubjects(datamanager: $datamanager) {
        count
        results {
          id
          value
          insertedAt
          sortOrder
        }
      }
    }
    """
  end

  def create_related_subject() do
    """
    mutation CreateRelatedSubject($input: CreateRelatedSubjectInput!) {
      createRelatedSubject(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          subjects {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def edit_subject() do
    """
    query EditSubject($id: ID!) {
      editSubject(id: $id) {
        id
        name
        language
        subjects {
          id
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_subject() do
    """
    mutation UpdateRelatedSubject($id: ID!, $input: UpdateRelatedSubjectInput!) {
      updateRelatedSubject(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          subjects {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def list_invoice_intervals() do
    """
    query ListInvoiceIntervals($datamanager: DatamanagerInput) {
      listInvoiceIntervals(datamanager: $datamanager) {
        count
        results {
          id
          day
          mode
        }
      }
    }
    """
  end

  def create_upsert_invoice_interval() do
    """
    mutation CreateUpsertInvoiceInterval($input: CreateUpsertInvoiceIntervalInput!) {
      createUpsertInvoiceInterval(input: $input) {
        errors {
          fields
          message
        }
        result {
          id
          day
          mode
        }
      }
    }
    """
  end

  def edit_invoice_interval() do
    """
    query EditInvoiceInterval($id: ID) {
      editInvoiceInterval(id: $id) {
        id
        day
        mode
      }
    }
    """
  end

  def list_subscription_intervals() do
    """
    query ListSubscriptionIntervals($datamanager: DatamanagerInput) {
      listSubscriptionIntervals(datamanager: $datamanager) {
        count
        results {
          id
          day
          mode
        }
      }
    }
    """
  end

  def create_upsert_subscription_interval() do
    """
    mutation CreateUpsertSubscriptionInterval($input: CreateUpsertSubscriptionIntervalInput!) {
      createUpsertSubscriptionInterval(input: $input) {
        errors {
          fields
          message
        }
        result {
          id
          day
          mode
        }
      }
    }
    """
  end

  def edit_subscription_interval() do
    """
    query EditSubscriptionInterval($id: ID) {
      editSubscriptionInterval(id: $id) {
        id
        day
        mode
      }
    }
    """
  end

  def list_image_property_settings() do
    """
    query ListImagePropertySettings($datamanager: DatamanagerInput) {
      listImagePropertySettings(datamanager: $datamanager) {
        count
        results {
          id
          useWith
          width
          height
        }
      }
    }
    """
  end

  def create_upsert_image_property_setting() do
    """
    mutation CreateUpsertImagePropertySetting($input: CreateUpsertImagePropertySettingInput!) {
      createUpsertImagePropertySetting(input: $input) {
        errors {
          fields
          message
        }
        result {
          id
          useWith
          width
          height
        }
      }
    }
    """
  end

  def edit_image_property_setting() do
    """
    query EditImagePropertySetting($id: ID) {
      editImagePropertySetting(id: $id) {
        id
        useWith
        width
        height
      }
    }
    """
  end

  def list_service_settings() do
    """
    query ListServiceSettings($datamanager: DatamanagerInput) {
      listServices(datamanager: $datamanager) {
        count
        results {
          id
          name
          description
          beginsAt
          endsAt
          type
          localizedType
          studyYearId
          studyYearLocalized
          insertedAt
        }
      }
    }
    """
  end

  def create_related_upsert_service() do
    """
    mutation CreateRelatedUpsertService($input: CreateRelatedUpsertServiceInput!) {
      createRelatedUpsertService(input: $input) {
        errors {
          fields
          message
        }
        result {
          id
          name
          description
          beginsAt
          endsAt
          type
          studyYearId
          serviceDetails {
            id
            serviceNameId
          }
          serviceFees {
            id
            monthRepeat
            price
            fixedDiscount
          }
        }
      }
    }
    """
  end

  def edit_service_setting() do
    """
    query EditServiceSetting($id: ID!) {
      editService(id: $id) {
        id
        name
        description
        beginsAt
        endsAt
        type
        studyYearId
        serviceDetails {
          id
          serviceNameId
        }
        serviceFees {
          id
          monthRepeat
          price
          fixedDiscount
        }
      }
    }
    """
  end

  def list_service_names() do
    """
    query ListServiceNames($datamanager: DatamanagerInput) {
      listServiceNames(datamanager: $datamanager) {
        count
        results {
          id
          value
          insertedAt
        }
      }
    }
    """
  end

  def create_related_service_name() do
    """
    mutation CreateRelatedServiceName($input: CreateRelatedServiceNameInput!) {
      createRelatedServiceName(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          serviceNames {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def edit_service_name() do
    """
    query EditServiceName($id: ID!) {
      editServiceName(id: $id) {
        id
        name
        language
        serviceNames {
          id
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_service_name() do
    """
    mutation UpdateRelatedServiceName($id: ID!, $input: UpdateRelatedServiceNameInput!) {
      updateRelatedServiceName(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          serviceNames {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def list_service_types() do
    """
    query ListServiceTypes($datamanager: DatamanagerInput) {
      listServiceTypes(datamanager: $datamanager) {
        count
        results {
          id
          value
          insertedAt
        }
      }
    }
    """
  end

  def create_related_service_type() do
    """
    mutation CreateRelatedServiceType($input: CreateRelatedServiceTypeInput!) {
      createRelatedServiceType(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          serviceTypes {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def edit_service_type() do
    """
    query EditServiceType($id: ID!) {
      editServiceType(id: $id) {
        id
        name
        language
        serviceTypes {
          id
          name
          language
          languageValue
        }
      }
    }
    """
  end

  def update_related_service_type() do
    """
    mutation UpdateRelatedServiceType($id: ID!, $input: UpdateRelatedServiceTypeInput!) {
      updateRelatedServiceType(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          language
          serviceTypes {
            id
            name
            language
          }
        }
      }
    }
    """
  end

  def list_students() do
    """
    query ListStudents($datamanager: DatamanagerInput) {
      listStudents(datamanager: $datamanager) {
        count
        results {
          id
          bookId
          name
          latin
          localizedGender
          studentImage {
            uri
          }
          dob
          tel
        }
      }
    }
    """
  end

  def create_related_student() do
    """
    mutation CreateRelatedStudent($input: CreateRelatedStudentInput!) {
      createRelatedStudent(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          bookId
          name
          latin
          gender
          dob
          tel
          contacts {
            id
            type
            value
          }
          studentRelatives {
            id
            relatedStudentId
            relativeId
          }
        }
      }
    }
    """
  end

  def edit_student() do
    """
    query EditStudent($id: ID!) {
      editStudent(id: $id) {
        id
        bookId
        name
        latin
        gender
        dob
        tel
        contacts {
          id
          type
          value
        }
        studentRelatives {
          id
          relatedStudentId
          relativeId
        }
        studentParents {
          id
          parentId
        }
        studentAddresses {
          id
          villageId
          studyYearId
          type
        }
        studentImages {
          id
          uri
        }
      }
    }
    """
  end

  def update_related_student() do
    """
    mutation UpdateRelatedStudent($id: ID!, $input: UpdateRelatedStudentInput!) {
      updateRelatedStudent(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          bookId
          name
          latin
          gender
          dob
          tel
          contacts {
            id
            type
            value
          }
          studentRelatives {
            id
            relatedStudentId
            relativeId
          }
          studentParents {
            id
            parentId
          }
          studentAddresses {
            id
            villageId
            studyYearId
            type
          }
          studentImages {
            id
            uri
          }
        }
      }
    }
    """
  end

  def create_upsert_current_enrollment_study_year() do
    """
    mutation CreateUpsertCurrentEnrollmentStudyYear($input: CreateUpsertCurrentEnrollmentStudyYearInput!) {
      createUpsertCurrentEnrollmentStudyYear(input: $input) {
        errors {
          fields
          message
        }
      }
    }
    """
  end

  def create_related_enrollment_setting() do
    """
    mutation CreateRelatedEnrollmentSetting($input: CreateRelatedEnrollmentSettingInput!) {
      createRelatedEnrollmentSetting(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
        }
      }
    }
    """
  end

  def list_enrollment_settings() do
    """
    query ListEnrollmentSettings($datamanager: DatamanagerInput) {
      listEnrollmentSettings(datamanager: $datamanager) {
        count
        results {
          id
          name
          sourceStudyYear {
            nameLocalized
          }
          destinationStudyYear {
            nameLocalized
          }
          sourceStudyYear {
            nameLocalized
          }
          seatDatetimeStart
          seatDatetimeEnd
          insertedAt
        }
      }
    }
    """
  end

  def update_related_enrollment_setting() do
    """
    mutation UpdateRelatedEnrollmentSetting($id: ID!, $input: UpdateRelatedEnrollmentSettingInput!) {
      updateRelatedEnrollmentSetting(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
        }
      }
    }
    """
  end

  def create_related_enrollment() do
    """
    mutation CreateRelatedEnrollment($input: CreateRelatedEnrollmentInput!) {
      createRelatedEnrollment(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
        }
      }
    }
    """
  end

  def list_enrollment() do
    """
    query ListEnrollment($datamanager: DatamanagerInput) {
      listEnrollments(datamanager: $datamanager) {
        count
        results {
          id
          studentService {
            serviceName {
              nameLocalized
            }
            student {
              name
              latin
              i18nGender {
                nameLocalized
              }
            }
          }
          enrollmentSettingDestination {
            serviceName {
              nameLocalized
            }
          }
          stateNameLocalized
        }
      }
    }
    """
  end

  def update_related_enrollment() do
    """
    mutation UpdateRelatedEnrollment($id: ID!, $input: UpdateRelatedEnrollmentInput!) {
      updateRelatedEnrollment(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
        }
      }
    }
    """
  end

  def edit_enrollment_setting() do
    """
    query EditEnrollmentSetting($id: ID!) {
      editEnrollmentSetting(id: $id) {
        id
        sourceStudyYearId
        destinationStudyYearId
        name
        seatDatetimeStart
        seatDatetimeEnd
        enrollmentSettingSources {
          id
          studyYearId
          subjectGroupingId
          serviceDetailId
        }
        enrollmentSettingDestinations {
          id
          academicDiscipline
          buildingRoomId
          maxSeat
          serviceDetailId
          serviceNameCalc
          studyYearId
          subjectGroupingId
        }
      }
    }
    """
  end

  def edit_enrollment() do
    """
    query EditEnrollment($id: ID!) {
      editEnrollment(id: $id) {
        id
        state
        enrollmentSettingDestinationId
        buildingRoomSeatId
        studentServiceId
        sourceStudyYearId
        destinationStudyYearId
        enrollmentStudentDrafts {
          id
          name
          nameEditable
          latin
          latinEditable
          dob
          dobEditable
          gender
          genderEditable
          tel
          telEditable
          email
          emailEditable
          facebook
          facebookEditable
          lineId
          lineIdEditable
        }
        enrollmentAddressDrafts {
          id
          type
          villageId
          villageIdEditable
        }
        enrollmentParentDrafts {
          id
          name
          nameEditable
          latin
          latinEditable
          job
          jobEditable
          tel
          telEditable
          type
          typeEditable
        }
        enrollmentPaymentAttachments {
          id
          bucket
          key
          type
          namespace
          note
        }
      }
    }
    """
  end

  def list_student_notes() do
    """
    query ListStudentNotes($datamanager: DatamanagerInput) {
      listStudentNotes(datamanager: $datamanager) {
        count
        results {
          id
          title
          noteAt
          insertedAt
        }
      }
    }
    """
  end

  def create_related_student_note() do
    """
    mutation CreateRelatedStudentNote($input: CreateRelatedStudentNoteInput!) {
      createRelatedStudentNote(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          title
          note
          noteAt
          attachments {
            id
            bucket
            key
            type
            namespace
          }
          studentNoteStudentServices {
            id
            studentServiceId
          }
          studentNoteStudentParents {
            id
            studentParentId
          }
          studentNoteEmployees {
            id
            employeeId
          }
        }
      }
    }
    """
  end

  def edit_student_note() do
    """
    query EditStudentNote($id: ID!) {
      editStudentNote(id: $id) {
        id
        title
        note
        noteAt
        attachments {
          id
          bucket
          key
          type
          namespace
        }
        studentNoteStudentServices {
          id
          studentServiceId
        }
        studentNoteStudentParents {
          id
          studentParentId
        }
        studentNoteEmployees {
          id
          employeeId
        }
      }
    }
    """
  end

  def update_related_student_note() do
    """
    mutation UpdateRelatedStudentNote($id: ID!, $input: UpdateRelatedStudentNoteInput!) {
      updateRelatedStudentNote(id: $id, input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          title
          note
          noteAt
          attachments {
            id
            bucket
            key
            type
            namespace
          }
          studentNoteStudentServices {
            id
            studentServiceId
          }
          studentNoteStudentParents {
            id
            studentParentId
          }
          studentNoteEmployees {
            id
            employeeId
          }
        }
      }
    }
    """
  end

  def list_student_note_report() do
    """
    query ListStudentNoteReport($datamanager: DatamanagerInput, $startDate: Date, $endDate: Date) {
      listStudentNoteReport(
        datamanager: $datamanager
        startDate: $startDate
        endDate: $endDate
      ) {
        count
        results {
          id
          studyYear {
            nameLocalized
          }
          serviceName {
            nameLocalized
          }
          student {
            name
            latin
            i18nGender {
              nameLocalized
            }
            s3ProfileUri
          }
          studentNotePerformanceImprovementLetter
          studentNoteWarningLetter
          studentNoteContract
          studentNoteOther
        }
      }
    }
    """
  end

  def get_student_note_report() do
    """
    query GetStudentNoteReport($id: ID!, $startDate: Date, $endDate: Date) {
      getStudentNoteReport(id: $id, startDate: $startDate, endDate: $endDate) {
        id
        studyYear {
          nameLocalized
        }
        serviceName {
          nameLocalized
        }
        student {
          name
          latin
          i18nGender {
            nameLocalized
          }
          s3ProfileUri
        }
        studentNotePerformanceImprovementLetter
        studentNoteWarningLetter
        studentNoteContract
        studentNoteOther
        attachments {
          id
          studentNote {
            id
            title
          }
          uri
          typeNameLocalized
        }
      }
    }
    """
  end

  def list_student_services() do
    """
    query ListStudentServices($datamanager: DatamanagerInput) {
      listStudentServices(datamanager: $datamanager) {
        count
        results {
          id
          subjectGrouping {
            id
          }
          isActive
          serviceDetailId
          studyYearLocalized {
            name
          }
          serviceTypeLocalized {
            name
          }
          serviceName {
            nameLocalized
          }
          student {
            id
            name
            latin
            gender
            localizedGender
            studentImage {
              uri
            }
            dob
            tel
          }
        }
      }
    }
    """
  end

  def create_related_upsert_student_service_log() do
    """
    mutation CreateRelatedUpsertStudentServiceLog($input: CreateRelatedUpsertStudentServiceLogInput!) {
      createRelatedUpsertStudentServiceLog(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          type
          reasons {
            id
          }
        }
      }
    }
    """
  end

  def list_student_service_logs() do
    """
    query ListStudentServiceLogs($datamanager: DatamanagerInput, $studentServiceId: ID!) {
      listStudentServiceLogs(
        datamanager: $datamanager
        filter: {studentServiceId: {eq: $studentServiceId}}
      ) {
        count
        results {
          id
          date
          typeValue
          calcName
        }
      }
    }
    """
  end

  def create_upsert_student_service() do
    """
    mutation CreateUpsertStudentService($input: CreateUpsertStudentServiceInput!) {
      createUpsertStudentService(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          isActive
          studentId
          studyYearId
          serviceDetailId
          serviceTypeId
          shiftType
          note
        }
      }
    }
    """
  end

  def create_student_service_transfer() do
    """
    mutation CreateStudentServiceTransfer($input: CreateStudentServiceTransferInput!) {
      createStudentServiceTransfer(input: $input) {
        id
      }
    }
    """
  end

  def batch_upgrade_student_service() do
    """
    mutation BatchUpgradeStudentService($input: BatchUpgradeStudentServiceInput!) {
      batchUpgradeStudentService(input: $input)
    }
    """
  end

  def get_timetable_as_table() do
    """
    query GetTimetableAsTable($subjectGroupingId: ID!, $serviceDetailId: ID!) {
      getTimetableAsTable(
        subjectGroupingId: $subjectGroupingId
        serviceDetailId: $serviceDetailId
      ) {
        id
        subjectGroupingId
        serviceDetailId
        headers {
          id
          value
        }
        times {
          id
          startTime
          endTime
          days {
            id
            subjectGroupingId
            subjectGroupingDetailId
            serviceDetailId
            daysOfWeekId
            daysOfWeekSortOrder
            startTime
            endTime
            subjectCalc
          }
        }
      }
    }
    """
  end

  def list_timetable_employees() do
    """
    query ListTimetableEmployees($datamanager: DatamanagerInput) {
      listTimetableEmployees(datamanager: $datamanager) {
        count
        results {
          id
          subjectGroupingDetailId
          localizedType
          startDate
          endDate
          employee {
            id
            name
            latin
            localizedGender
            tel
            localizedType
          }
          insertedAt
        }
      }
    }
    """
  end

  def bulk_create_upsert_timetable() do
    """
    mutation BulkCreateUpsertTimetable($input: BulkCreateUpsertTimetableInput!) {
      bulkCreateUpsertTimetable(input: $input) {
        errors {
          fields
          message
        }
        result {
          id
          subjectGroupingId
          serviceDetailId
        }
      }
    }
    """
  end

  def create_related_upsert_timetable_employee() do
    """
    mutation CreateRelatedUpsertTimetableEmployee($input: CreateRelatedUpsertTimetableEmployeeInput!) {
      createRelatedUpsertTimetableEmployee(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          employeeId
          type
          startDate
          endDate
          timetableEmployeeTimetables {
            id
            timetableId
          }
        }
      }
    }
    """
  end

  def list_root_menu() do
    """
    query ListRootMenu {
      listRootMenus {
        id
        iconClass
        localizedGettextId
        position
        gettextId
        path
        permissionKey
        activePaths {
          id
          op
          path
        }
        menuPermissions {
          id
          permissionId
        }
        menus {
          id
          iconClass
          localizedGettextId
          position
          gettextId
          path
          permissionKey
          activePaths {
            id
            op
            path
          }
          menuPermissions {
            id
            permissionId
          }
          menus {
            id
            iconClass
            localizedGettextId
            position
            gettextId
            path
            permissionKey
            activePaths {
              id
              op
              path
            }
            menuPermissions {
              id
              permissionId
            }
          }
        }
      }
    }
    """
  end

  def create_related_upsert_menu() do
    """
    mutation CreateRelatedUpsertMenu($input: CreateRelatedUpsertMenuInput!) {
      createRelatedUpsertMenu(input: $input) {
        errors {
          fields
          message
        }
        result {
          id
          iconClass
          localizedGettextId
          position
          gettextId
          path
          permissionKey
          activePaths {
            id
            op
            path
          }
          menuPermissions {
            id
            permissionId
          }
        }
      }
    }
    """
  end

  def list_roles() do
    """
    query ListRoles($datamanager: DatamanagerInput) {
      listRoles(datamanager: $datamanager) {
        count
        results {
          id
          name
          description
        }
      }
    }
    """
  end

  def create_related_upsert_role() do
    """
    mutation CreateRelatedUpsertRole($input: CreateRelatedUpsertRoleInput!) {
      createRelatedUpsertRole(input: $input) {
        errors {
          message
          fields
        }
        result {
          id
          name
          description
          rolePermissions {
            id
            permissionId
          }
        }
      }
    }
    """
  end

  def edit_role() do
    """
    query EditRole($id: ID!) {
      editRole(id: $id) {
        id
        name
        description
        rolePermissions {
          id
          permissionId
        }
      }
    }
    """
  end

  def list_users() do
    """
    query ListUsers($datamanager: DatamanagerInput) {
      listUsers(datamanager: $datamanager) {
        count
        results {
          id
          fullName
          emailOrPhone
          bucket
          bucketFolder
          superUser
          active
          picture
          employee {
            employeeCalc
          }
        }
      }
    }
    """
  end

  def edit_user() do
    """
    query EditUser($id: String!) {
      editUser(id: $id) {
        id
        emailOrPhone
        active
        superUser
        fullName
        employeeId
        studentId
        bucket
        bucketFolder
        userRoles {
          id
          isDefault
          roleId
        }
      }
    }
    """
  end

  def update_related_user() do
    """
    mutation UpdateRelatedUser($id: ID!, $input: UpdateRelatedUserInput!) {
      updateRelatedUser(id: $id, input: $input) {
        errors {
          fields
          message
        }
        result {
          id
          emailOrPhone
          active
          superUser
          fullName
          employeeId
          studentId
          bucket
          bucketFolder
          userRoles {
            id
            isDefault
            roleId
          }
        }
      }
    }
    """
  end
end
