import { subscribe as watch } from "@parcel/watcher";
import { execSync } from "child_process";
import type { Event, Options } from "@parcel/watcher";
import path from "path";

async function runCodegen(): Promise<void> {
  console.log("🔄 Running codegen...");
  try {
    const result = execSync("npm run codegen");
    console.log(result.toString());
  } catch (error) {
    console.error("Error running codegen:", error);
  }
}

async function startWatching(): Promise<void> {
  console.log("👀 Watching for GraphQL file changes...");

  // Initial run
  await runCodegen();

  const options: Options = {
    ignore: ["node_modules/**"],
  };
  const watchPath = path.join(process.cwd(), "graphql");
  // Start watching
  await watch(
    watchPath,
    async (error: Error | null, events: Event[]) => {
      if (error) {
        console.error("Watch error:", error);
        return;
      }

      if (events.length > 0) {
        console.log("📝 GraphQL files changed, regenerating...");
        await runCodegen();
      }
    },
    options
  );
}

startWatching().catch((error) => {
  console.error("Fatal error:", error);
  process.exit(1);
});
