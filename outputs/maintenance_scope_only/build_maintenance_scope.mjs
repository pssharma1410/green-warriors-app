import fs from "node:fs/promises";
import path from "node:path";
import { SpreadsheetFile, Workbook } from "@oai/artifact-tool";

const outputDir = "/Users/abc_1/Desktop/green_warrior_app/outputs/maintenance_scope_only";
const outputPath = path.join(outputDir, "greenwarriors_maintenance_scope_list.xlsx");

const colors = {
  deep: "#0F3D35",
  green: "#1D6B4F",
  mint: "#DFF4E6",
  pale: "#F7FBF6",
  blue: "#EAF2FF",
  amber: "#FFF2CC",
  red: "#FDEAEA",
  white: "#FFFFFF",
  ink: "#1F2937",
  line: "#C9D7C2",
};

const includedRows = [
  ["App bug fixes", "Fix bugs found in existing mobile app screens and flows.", "App", "As needed", "Existing delivered app flows."],
  ["Backend bug fixes", "Fix API errors, validation issues, login/session issues, and server-side defects in existing flows.", "Backend", "As needed", "Covers existing backend endpoints and business logic."],
  ["AWS/server health checks", "Check backend service health, deployment status, logs, and basic server availability.", "Server", "Routine", "Basic health status and availability review."],
  ["Play Store update support", "Prepare and upload app update builds when maintenance fixes need a store release.", "Release", "When release is needed", "Store account access must be provided by client."],
  ["Small UI/text corrections", "Update spelling mistakes, labels, button text, small spacing issues, and minor visual corrections.", "App", "As needed", "Small corrections in existing screens."],
  ["Minor feature enhancements", "Add small improvements to existing screens or flows after short confirmation from the client.", "App + Backend", "As agreed", "Scope is confirmed before work starts."],
  ["Crash and error log review", "Review reported crashes, backend errors, and logs to identify defects.", "App + Backend", "Routine", "Requires access to logs/monitoring where available."],
  ["Database backup check", "Verify that backup process/checkpoints are available and report if action is needed.", "Backend", "Routine", "Backup status check and client update."],
  ["Security and dependency checks", "Review important dependency or platform warnings and apply small safe updates when needed.", "App + Backend", "As needed", "Small safe updates where practical."],
  ["Minor API corrections", "Adjust small request/response issues, error messages, and edge cases in existing APIs.", "Backend", "As needed", "Small corrections in existing APIs."],
  ["Performance/stability checks", "Check slow screens, repeated API failures, loading issues, and basic app responsiveness problems.", "App + Backend", "As needed", "Basic responsiveness and stability review."],
  ["User issue triage", "Review client-reported issues and identify whether it is app, backend, server, store, or third-party related.", "Support", "As needed", "Clear issue details/screenshots should be shared by client."],
  ["Release coordination", "Coordinate build, backend deployment, and app release steps for maintenance fixes.", "Release", "When release is needed", "Subject to store review timelines and account access."],
];

const checklistRows = [
  ["App opens correctly", "Check app launch and login screen availability.", "Routine"],
  ["Backend health endpoint", "Confirm backend is responding normally.", "Routine"],
  ["Login/session flow", "Verify existing login/session behavior if client reports issue.", "As needed"],
  ["Main user flows", "Spot-check important existing flows after maintenance changes.", "As needed"],
  ["Server logs", "Review recent backend errors when issue is reported.", "As needed"],
  ["App build", "Create release build when app update is required.", "When release is needed"],
  ["Store submission", "Support Play Store submission for maintenance release.", "When release is needed"],
  ["Client update", "Share short status update about completed fixes or issues found.", "After work is done"],
];

const priorityRows = [
  ["Critical", "App/backend is down, login not working for active users, or core existing flow is blocked.", "Handle first and update client as soon as possible."],
  ["High", "Important existing feature has a bug but app is still usable.", "Fix after critical issues."],
  ["Medium", "UI/text issue, non-blocking bug, or minor flow correction.", "Fix in normal maintenance queue."],
  ["Low", "Cosmetic polish, small content correction, or improvement suggestion.", "Pick up when higher-priority items are clear."],
];

function setColumns(sheet, widths, maxRows = 90) {
  widths.forEach((width, index) => {
    sheet.getRangeByIndexes(0, index, maxRows, 1).format.columnWidthPx = width;
  });
}

function rowHeight(sheet, row, height, cols = 6) {
  sheet.getRangeByIndexes(row - 1, 0, 1, cols).format.rowHeightPx = height;
}

function mergeValue(sheet, address, value, opts = {}) {
  const range = sheet.getRange(address);
  range.merge();
  range.values = [[value]];
  range.format.wrapText = opts.wrap === false ? false : true;
  if (opts.fill) range.format.fill = opts.fill;
  if (opts.font) range.format.font = opts.font;
  if (opts.borders) range.format.borders = opts.borders;
  return range;
}

function header(range) {
  range.format.fill = colors.deep;
  range.format.font = { bold: true, color: colors.white };
  range.format.wrapText = true;
  range.format.borders = { preset: "outside", style: "thin", color: colors.deep };
}

function body(range, fill = colors.pale) {
  range.format.fill = fill;
  range.format.font = { color: colors.ink };
  range.format.wrapText = true;
  range.format.borders = {
    insideHorizontal: { style: "thin", color: colors.line },
    insideVertical: { style: "thin", color: colors.line },
    bottom: { style: "thin", color: colors.line },
  };
}

function sectionTitle(sheet, row, title, subtitle) {
  mergeValue(sheet, `A${row}:E${row}`, title, {
    fill: colors.green,
    font: { bold: true, color: colors.white, size: 13 },
  });
  mergeValue(sheet, `A${row + 1}:E${row + 1}`, subtitle, {
    fill: colors.mint,
    font: { color: colors.ink },
  });
  rowHeight(sheet, row, 28, 5);
  rowHeight(sheet, row + 1, 34, 5);
}

await fs.mkdir(outputDir, { recursive: true });

const workbook = Workbook.create();
const sheet = workbook.worksheets.add("Maintenance Scope");
sheet.showGridLines = false;
setColumns(sheet, [240, 560, 150, 180, 360], 90);

mergeValue(sheet, "A1:E1", "GreenWarriors App Maintenance Scope", {
  fill: colors.deep,
  font: { bold: true, color: colors.white, size: 18 },
});
mergeValue(sheet, "A2:E2", "Single-sheet list of what will be provided under app, backend, server, release, and support maintenance.", {
  fill: colors.green,
  font: { color: colors.white, size: 11 },
});
rowHeight(sheet, 1, 36, 5);
rowHeight(sheet, 2, 42, 5);

sheet.getRange("A4:E4").values = [["Summary", "Details", "", "", ""]];
header(sheet.getRange("A4:E4"));
sheet.getRange("A5:E7").values = [
  ["Purpose", "Maintenance clarity only", "", "", ""],
  ["Pricing", "Not mentioned in this sheet", "", "", ""],
  ["Minor enhancements", "Small improvements can be handled after client confirmation", "", "", ""],
];
body(sheet.getRange("A5:E7"), colors.blue);
for (let row = 5; row <= 7; row += 1) rowHeight(sheet, row, 42, 5);

sectionTitle(sheet, 10, "Included Maintenance Items", "What I will provide for the existing GreenWarriors app/backend.");
sheet.getRange("A12:E12").values = [["Maintenance Item", "What I Will Provide", "Area", "When", "Notes"]];
header(sheet.getRange("A12:E12"));
sheet.getRange(`A13:E${includedRows.length + 12}`).values = includedRows;
body(sheet.getRange(`A13:E${includedRows.length + 12}`));
sheet.getRange(`C13:D${includedRows.length + 12}`).format.fill = colors.amber;
for (let row = 13; row <= includedRows.length + 12; row += 1) rowHeight(sheet, row, 76, 5);

let start = includedRows.length + 15;
sectionTitle(sheet, start, "Routine Maintenance Checklist", "Simple recurring/check-as-needed checks.");
sheet.getRange(`A${start + 2}:C${start + 2}`).values = [["Checklist Item", "What Will Be Checked", "When"]];
header(sheet.getRange(`A${start + 2}:C${start + 2}`));
sheet.getRange(`A${start + 3}:C${start + checklistRows.length + 2}`).values = checklistRows;
body(sheet.getRange(`A${start + 3}:C${start + checklistRows.length + 2}`));
sheet.getRange(`C${start + 3}:C${start + checklistRows.length + 2}`).format.fill = colors.blue;
for (let row = start + 3; row <= start + checklistRows.length + 2; row += 1) rowHeight(sheet, row, 60, 5);

start = start + checklistRows.length + 5;
sectionTitle(sheet, start, "Support Priority Handling", "How reported maintenance issues will be categorized.");
sheet.getRange(`A${start + 2}:C${start + 2}`).values = [["Priority", "Example", "Handling"]];
header(sheet.getRange(`A${start + 2}:C${start + 2}`));
sheet.getRange(`A${start + 3}:C${start + priorityRows.length + 2}`).values = priorityRows;
body(sheet.getRange(`A${start + 3}:C${start + priorityRows.length + 2}`));
sheet.getRange(`A${start + 3}:A${start + priorityRows.length + 2}`).format.fill = colors.amber;
for (let row = start + 3; row <= start + priorityRows.length + 2; row += 1) rowHeight(sheet, row, 70, 5);

sheet.freezePanes.freezeRows(12);

const check = await workbook.inspect({
  kind: "sheet,table",
  sheetId: "Maintenance Scope",
  range: "A1:E60",
  include: "values,formulas",
  tableMaxRows: 65,
  tableMaxCols: 5,
  tableMaxCellChars: 100,
});
console.log("SINGLE_SHEET_CHECK");
console.log(check.ndjson);

const sheetCheck = await workbook.inspect({
  kind: "sheet",
  include: "name",
});
console.log("SHEET_COUNT_CHECK");
console.log(sheetCheck.ndjson);

const errorCheck = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 100 },
  summary: "formula error scan",
});
console.log("FORMULA_ERROR_CHECK");
console.log(errorCheck.ndjson);

const preview = await workbook.render({
  sheetName: "Maintenance Scope",
  autoCrop: "all",
  scale: 1,
  format: "png",
});
await fs.writeFile(
  path.join(outputDir, "maintenance_scope_single_sheet.png"),
  new Uint8Array(await preview.arrayBuffer()),
);

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(outputPath);
console.log(`SAVED ${outputPath}`);
