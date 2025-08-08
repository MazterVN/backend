import type { CodegenConfig } from "@graphql-codegen/cli";
import { execSync } from "child_process";
const config: CodegenConfig = {
  overwrite: true,
  schema: "http://127.0.0.1:4000/gql",
  documents: "graphql/**/*.graphql",
  generates: {
    "./schema.graphql": {
      plugins: ["schema-ast"],
    },
    "./lib/generated/graphql.ex": {
      plugins: ["elixir-document-nodes"],
      config: {
        namingConvention: "change-case-all#snakeCase",
        moduleName: "Sms.GeneratedGraphQL",
      },
      hooks: {
        afterOneFileWrite: (args) => {
          try {
            execSync(`yes | mix sms.gen.permission_resource_enum`);
            console.log(`Successfully generated permission resource enum`);
            execSync(`mix format ${args}`);
          } catch (error) {
            console.error(`Error formatting file: ${error}`);
          }
        },
      },
    },
  },
};
export default config;
