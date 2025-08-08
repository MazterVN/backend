# SMS - School Management System

A comprehensive school management system built with Elixir/Phoenix and Ash Framework.

## Project Structure

Hello! This section outlines the structure of the SMS project.

```
lib/
├── ash_extensions/      # Custom Ash Framework extensions
├── auth/               # Authentication related modules
├── sample/             # Sample code and examples
├── sms/               # Main application code
│   ├── accounts/      # User accounts and authentication
│   ├── addresses/     # Address management
│   ├── grades/        # Grade management
│   │   └── resources/
│   │       ├── current_study_year.ex
│   │       ├── grade.ex
│   │       ├── grade_level.ex
│   │       └── subject.ex
│   ├── intervals/     # Time interval management
│   ├── medias/        # Media file handling
│   ├── students/      # Student management
│   │   └── resources/
│   │       ├── enrollment.ex
│   │       ├── student_address.ex
│   │       ├── student_image.ex
│   │       └── student_parent.ex
│   └── other modules...
├── sms_web/           # Web interface and controllers
└── utils/             # Utility functions and helpers
```

## Features

- Student Management
- Grade Management
- Enrollment System
- Attendance Tracking
- Media Management
- Parent Portal
- Role-based Access Control
- Multi-language Support (English/Khmer)

## Technology Stack

- **Framework**: Phoenix Framework
- **ORM**: Ash Framework
- **Database**: PostgreSQL
- **API**: GraphQL with Absinthe
- **Authentication**: Custom auth system

## Getting Started

### Prerequisites

- Elixir 1.14 or later
- Erlang 25 or later
- PostgreSQL 12 or later
- Node.js 16 or later (for assets)

### Setup

1. Clone the repository
2. Install dependencies:
   ```bash
   mix setup
   ```
3. Create and migrate database:
   ```bash
   mix ecto.setup
   ```
4. Start Phoenix server:
   ```bash
   mix phx.server
   ```

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

### Environment Variables

Create a `.env` file in the root directory with:

```bash
SMS_ACTOR_ID=<yourId>  # Required for development
DATABASE_URL=<your_database_url>
SECRET_KEY_BASE=<your_secret_key>
```

For testing, create a `.test.env` file with similar configuration.

## Development

### Running Tests

- Create test database:
  ```bash
  MIX_ENV=test mix ecto.create
  ```
- Run all tests:
  ```bash
  mix test
  ```
- Run specific test file:
  ```bash
  mix test test/path/to/file_test.exs
  ```
- Run specific test line:
  ```bash
  mix test test/path/to/file_test.exs:line_number
  ```

### GraphQL Queries

Example query with context:

```elixir
defmodule Sample.Module do
  def run do
    document = """
    query Query(
      $datamanager: DatamanagerInput
    ) {
      listStudyYears(datamanager: $datamanager) {
        count
        results {
          id
          value
          sortOrder
        }
      }
    }
    """

    options = [
      variables: %{},
      context: %{actor: Sms.actor(), context: %{language: :km, tz: "Asia/Phnom_Penh"}}
    ]

    Absinthe.run(document, SmsWeb.GraphqlSchema, options)
  end
end
```

## Deployment

Ready to run in production? Please [check our deployment guides](https://hexdocs.pm/phoenix/deployment.html).

## Learn More

- [Phoenix Framework](https://www.phoenixframework.org/)
- [Ash Framework](https://ash-hq.org/)
- [Absinthe GraphQL](https://hexdocs.pm/absinthe/overview.html)

## Many-to-Many Relationships

For examples of `many_to_many` and `has_many` relationships, see `student_parent.ex`.

## Graphql Codegen to elixir function

1. codegen.ts
2. download schema.graphql
3. parse graphql/\*_/_.graphql to elixir function
   Sample
   filename:`graphql/StudyYear.graphql`
   ```graphql
   query ListStudyYears($datamanager: DatamanagerInput) {
     listStudyYears(datamanager: $datamanager) {
       count
       results {
         id
         value
         sortOrder
       }
     }
   }
   ```

filename:`lib/sms/generated/graphql.ex`

```elixir
defmodule Sms.Generated.Graphql do
  def list_study_year() do
    """
    query ListStudyYears(
      $datamanager: DatamanagerInput
    ) {
      listStudyYears(datamanager: $datamanager) {
        count
        results {
          id
          value
          sortOrder
        }
      }
    }
    """
  end

  def list_student_service() do
    """
    query ListStudentServiceWithAttendanceReport(
      $datamanager: DatamanagerInput
      $startDate: Date
      $endDate: Date
    ) {
      listStudentServices(datamanager: $datamanager, startDate: $startDate, endDate: $endDate) {
        count
        results {
          id
          serviceName
          student {
            id
          }
        }
      }
    }
    """
  end
end
```

## Ash create upsert

### Ash Upsert Options

#### `upsert?: true`

- Enables upserting (updating if record exists, creating if it doesn't)

#### `upsert_identity: :unique`

- Specifies which identity to use for upserting
- Translates to SQL: `ON CONFLICT ("student_service_id", "subject_grouping_detail_id")`

#### `upsert_fields: [:score]`

- Defines which fields should be updated during upsert
- Translates to SQL: `DO UPDATE SET score = EXCLUDED.score`
