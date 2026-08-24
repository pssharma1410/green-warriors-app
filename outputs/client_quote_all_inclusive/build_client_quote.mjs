import fs from "node:fs/promises";
import path from "node:path";
import { SpreadsheetFile, Workbook } from "@oai/artifact-tool";

const outputDir = "/Users/abc_1/Desktop/green_warrior_app/outputs/client_quote_all_inclusive";
const outputPath = path.join(outputDir, "greenwarriors_next_phase_all_inclusive_quote.xlsx");

const colors = {
  deep: "#0F3D35",
  green: "#1D6B4F",
  mint: "#DFF4E6",
  pale: "#F7FBF6",
  blue: "#EAF2FF",
  amber: "#FFF2CC",
  coral: "#FDEAEA",
  white: "#FFFFFF",
  ink: "#1F2937",
  muted: "#6B7280",
  line: "#C9D7C2",
};

const packageTotal = 75000;
const packageTotalLabel = "INR 75,000";

const summaryRows = [
  ["Project", "GreenWarriors App - Next Phase Development"],
  ["Quote Type", "All-inclusive package"],
  ["Package Amount", packageTotalLabel],
  ["Included Scope", "Feature development, frontend/backend changes, payment flow, AI plant recognition MVP, testing support, release support, and basic maintenance support window."],
  ["Validity", "This quote is valid for 15 days from sharing date."],
  ["Important Note", "Cloud bills, third-party provider fees, payment gateway charges, Play Store/Apple fees, SMS/email credits, and AI provider usage fees are not included."],
];

const packageRows = [
  ["Driver login full flow", "Included", "Role-aware driver login, secure session handling, password reset support, driver home routing, blocked/pending states, logout, and driver profile entry state."],
  ["Driver job and delivery flow", "Included", "Job list, active job detail, pickup action, delivery proof photo, receiver name, notes, status feedback, retry states, and UI polish."],
  ["AI plant image recognition MVP", "Included", "Camera/gallery upload, backend recognition endpoint, confidence-ranked plant suggestions, manual override, and form prefill for inventory/request workflows."],
  ["In-app payment flow", "Included", "Pricing/plan screen, checkout start, payment result, payment history/receipt view, entitlement status, failed-payment recovery, backend payment APIs, and webhook handling."],
  ["Admin and stock request flow improvements", "Included", "Admin review/matching improvements, request status timeline, match flow alignment, driver assignment readiness, and role-based response handling."],
  ["Nursery inventory improvements", "Included", "Inventory create/edit improvements, photo handling, category/price/quantity validation, AI-assisted autofill, and upload progress states."],
  ["Testing and release support", "Included", "Focused tests for changed flows, API contract checks, build verification, Play Store update support, and deployment coordination."],
  ["Maintenance support window", "Included", "Bug fixes, minor text/UI corrections, backend health checks, release issue handling, and small stability fixes during the agreed support window after delivery."],
];

const featureRows = [
  ["F01", "Driver login full flow", "Phase 1", "High", "Drivers need a safe, role-specific login and landing experience before using delivery features.", "Login, route protection, session reuse, reset password, profile entry state, pending/blocked states.", "Driver account flow, auth response role/status, /auth/me compatibility, permissions, audit/logging, tests.", "Driver signs in and lands on driver workspace without accessing non-driver areas."],
  ["F02", "Driver jobs and delivery operations", "Phase 1", "High", "Delivery actions convert matched stock requests into completed operational work.", "Job list, filters, active job detail, pickup, proof photo, receiver name, notes, feedback states.", "Driver job state validation, proof photo storage, timestamps, permission checks, request events.", "Assigned jobs move through pickup and delivery with proof visible to authorized users."],
  ["F03", "AI plant image recognition MVP", "Phase 1", "High", "Photo-based recognition reduces typing, spelling mismatch, and category mistakes.", "Upload screen, recognition progress, ranked suggestions, manual edit, reusable form prefill.", "Multipart recognition API, provider abstraction, plant catalog mapping, confidence threshold, result logs.", "User uploads photo, receives editable suggestions, and submits inventory/request normally."],
  ["F04", "In-app payment flow", "Phase 2", "High", "Payments allow selected capabilities to be managed inside the app clearly.", "Plan screen, checkout flow, result screen, receipt/history view, entitlement-aware UI.", "Checkout/payment APIs, webhook verification, entitlement records, idempotency, receipt state.", "Payment result updates server-confirmed entitlement and user sees correct access state."],
  ["F05", "Nursery inventory improvements", "Phase 1", "High", "Better listings improve matching quality and admin review speed.", "Create/edit polish, multi-photo handling, category chips, quantity/price validation, upload progress.", "Listing validation, photo limits, DTO consistency, approval status handling, suggestion refresh.", "Nurseries submit complete listings with clear validation and status."],
  ["F06", "Stock request and matching journey", "Phase 1", "High", "The request-to-match journey is the core marketplace workflow.", "Request creation, AI photo assistance, suggestions, detail, status timeline, confirm received, issue reporting.", "Request/match APIs, status events, driver job creation from matches, role-specific DTOs.", "Request moves from submitted to matched, delivery, confirmation, or issue state."],
  ["F07", "Admin control center and approvals", "Phase 1", "High", "Admins need reliable controls for approvals, listings, matches, and assignments.", "Dashboard filters, account/listing detail, approve/reject reasons, match candidate finder, assignment UI.", "Admin approval/match/assignment endpoints, reason capture, audit records, permissions.", "Admin can review evidence, approve/reject, match stock, and trigger driver work."],
  ["F08", "Notifications and reminders", "Optional Later", "Medium", "Notifications reduce missed action points across approvals, pickups, deliveries, and payments.", "Notification center, badges, deep links, read/unread states.", "Notification records, event triggers, templates, delivery provider integration.", "Important events create actionable notifications."],
  ["F09", "Profile, settings, and support", "Optional Later", "Medium", "Profile and support reduce manual coordination.", "Profile screen, password/security actions, support/contact form, account status display.", "Profile update APIs, validation, support endpoint, role permissions.", "Users can update allowed profile details and request support."],
];

const frontendRows = [
  ["Driver login", "Login screen updates, driver-specific entry, route protection, pending/blocked states, secure session reuse, reset password, logout.", "High"],
  ["Driver workspace", "Jobs list, active job screen, pickup/delivery actions, delivery proof photo, receiver details, profile/on-duty section.", "High"],
  ["AI recognition", "Photo picker/camera, recognition loading state, confidence suggestions, edit-before-submit, reuse in inventory and request forms.", "High"],
  ["Payments", "Plan/pricing screen, checkout redirect/start state, success/failure result, paid feature locks, entitlement display, receipt/history view.", "High"],
  ["Inventory", "Create/edit forms, multiple photos, category selection, price/quantity validation, upload progress, AI-assisted autofill.", "High"],
  ["Stock requests", "Request creation, suggestion picker, status timeline, match result review, confirm received, issue reporting.", "High"],
  ["Admin", "Admin dashboard filters, approval actions, detail views, match candidate finder, driver assignment readiness.", "High"],
  ["Support polish", "Consistent loading/error/empty states, user-safe messages, text cleanup, responsive spacing.", "Medium"],
];

const backendRows = [
  ["Auth and roles", "Driver role/account support, auth response role/status, secure session compatibility, /auth/me response alignment, permission tests.", "High"],
  ["Driver jobs", "Pickup/delivery state validation, proof photo storage, timestamping, role-based access, request event updates.", "High"],
  ["AI recognition", "Plant recognition endpoint, ML/provider abstraction, plant catalog mapping, result confidence, manual override metadata.", "High"],
  ["Payments", "Checkout/payment intent API, webhook verification, entitlement table, idempotency, receipt/refund/cancel states.", "High"],
  ["Inventory", "Listing validation, photo limits, approval status consistency, DTO mapping, update behavior, suggestion refresh.", "High"],
  ["Stock requests", "Request/match APIs, status timeline events, driver job creation from match, role-scoped response fields.", "High"],
  ["Admin", "Approval/rejection reason, match transactions, driver assignment endpoints, audit/event records.", "High"],
  ["Maintenance support", "Backend health checks, minor bug fixes, small API correction support, deployment troubleshooting during support window.", "Medium"],
];

const milestoneRows = [
  ["Milestone 1", "Kickoff and driver login foundation", "30%", "INR 22,500", "Start of work"],
  ["Milestone 2", "Core feature implementation", "40%", "INR 30,000", "After driver flow, AI MVP, inventory/request updates, and payment flow are functionally ready"],
  ["Milestone 3", "Testing, release, and support handover", "30%", "INR 22,500", "Before final build/release handover"],
];

const maintenanceRows = [
  ["Included support", "Bug fixes for delivered scope, small UI/text corrections, backend health checks, release issue fixes, and basic stability support after delivery."],
  ["Response handling", "Issues are reviewed based on severity and impact. Critical release issues are prioritized first."],
  ["Release support", "One production update cycle support is included after the next phase is completed."],
  ["Not included", "New modules, major redesign, new paid features beyond agreed scope, third-party fees, cloud bills, AI provider charges, payment gateway charges, and large database migrations."],
  ["Change requests", "Any new feature or major scope change after approval will be estimated separately before starting."],
];

function setColumns(sheet, widths, maxRows = 120) {
  widths.forEach((width, index) => {
    sheet.getRangeByIndexes(0, index, maxRows, 1).format.columnWidthPx = width;
  });
}

function rowHeight(sheet, row, height, cols = 10) {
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

function title(sheet, titleText, subtitleText, lastCol) {
  sheet.showGridLines = false;
  mergeValue(sheet, `A1:${lastCol}1`, titleText, {
    fill: colors.deep,
    font: { bold: true, color: colors.white, size: 18 },
  });
  mergeValue(sheet, `A2:${lastCol}2`, subtitleText, {
    fill: colors.green,
    font: { color: colors.white, size: 11 },
  });
  rowHeight(sheet, 1, 36, 12);
  rowHeight(sheet, 2, 42, 12);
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

function createSummary(workbook) {
  const sheet = workbook.worksheets.add("Quote Summary");
  title(sheet, "GreenWarriors Next Phase - All-Inclusive Quote", "Client-facing quotation covering feature development, backend/frontend work, release support, and included maintenance support scope.", "H");
  setColumns(sheet, [170, 330, 170, 170, 170, 210, 210, 240], 80);

  mergeValue(sheet, "A4:B4", "Package Amount", {
    fill: colors.mint,
    font: { bold: true, color: colors.deep, size: 13 },
    borders: { preset: "outside", style: "thin", color: colors.line },
  });
  mergeValue(sheet, "C4:E6", "", {
    fill: colors.white,
    font: { bold: true, color: colors.deep, size: 22 },
    borders: { preset: "outside", style: "thin", color: colors.line },
  });
  sheet.getRange("C4").values = [[packageTotalLabel]];
  mergeValue(sheet, "F4:H6", "Includes next phase features plus basic maintenance support window. No separate maintenance line item is shown in this quotation.", {
    fill: colors.amber,
    font: { bold: true, color: colors.ink },
    borders: { preset: "outside", style: "thin", color: colors.line },
  });
  rowHeight(sheet, 4, 30, 8);
  rowHeight(sheet, 5, 30, 8);
  rowHeight(sheet, 6, 30, 8);

  sheet.getRange("A9:B9").values = [["Item", "Details"]];
  header(sheet.getRange("A9:B9"));
  sheet.getRange("A10:B15").values = summaryRows;
  body(sheet.getRange("A10:B15"));
  for (let r = 10; r <= 15; r += 1) {
    const height = r === 13 ? 92 : r === 15 ? 104 : 58;
    rowHeight(sheet, r, height, 8);
  }

  mergeValue(sheet, "D9:H9", "Client Message", {
    fill: colors.deep,
    font: { bold: true, color: colors.white },
  });
  mergeValue(sheet, "D10:H15", "This quote covers the next phase of GreenWarriors app development including driver login, driver job flow, AI plant recognition MVP, payment flow, admin/stock improvements, frontend/backend changes, testing support, release coordination, and basic maintenance support after delivery. Any new feature outside the approved scope will be estimated separately.", {
    fill: colors.white,
    font: { color: colors.ink, size: 12 },
    borders: { preset: "outside", style: "thin", color: colors.line },
  });
  sheet.freezePanes.freezeRows(9);
}

function createPackage(workbook) {
  const sheet = workbook.worksheets.add("Included Package");
  title(sheet, "Included Package Scope", "Everything listed here is included in the all-inclusive package amount.", "D");
  setColumns(sheet, [270, 120, 720, 190], 90);
  sheet.getRange("A4:C4").values = [["Scope Area", "Status", "Included Details"]];
  header(sheet.getRange("A4:C4"));
  sheet.getRange(`A5:C${packageRows.length + 4}`).values = packageRows;
  body(sheet.getRange(`A5:C${packageRows.length + 4}`));
  sheet.getRange(`B5:B${packageRows.length + 4}`).format.fill = colors.mint;
  for (let r = 5; r <= packageRows.length + 4; r += 1) rowHeight(sheet, r, 72, 4);
  const table = sheet.tables.add(`A4:C${packageRows.length + 4}`, true, "IncludedPackageTable");
  table.style = "TableStyleMedium4";
  table.showFilterButton = true;
  sheet.freezePanes.freezeRows(4);
}

function createFeatures(workbook) {
  const sheet = workbook.worksheets.add("Feature Wise Scope");
  title(sheet, "Feature Wise Frontend + Backend Scope", "Detailed next-phase feature list with reason, frontend priority, backend side changes, and acceptance criteria.", "H");
  setColumns(sheet, [56, 220, 110, 92, 310, 390, 380, 330], 90);
  const headers = ["ID", "Feature", "Phase", "Priority", "Why Needed", "Frontend Scope", "Backend Side Changes", "Done When"];
  sheet.getRange("A4:H4").values = [headers];
  header(sheet.getRange("A4:H4"));
  sheet.getRange(`A5:H${featureRows.length + 4}`).values = featureRows;
  body(sheet.getRange(`A5:H${featureRows.length + 4}`));
  sheet.getRange(`C5:D${featureRows.length + 4}`).format.fill = colors.amber;
  for (let r = 5; r <= featureRows.length + 4; r += 1) rowHeight(sheet, r, 98, 8);
  const table = sheet.tables.add(`A4:H${featureRows.length + 4}`, true, "FeatureScopeTable");
  table.style = "TableStyleMedium7";
  table.showFilterButton = true;
  sheet.freezePanes.freezeRows(4);
}

function createWorkBreakdown(workbook) {
  const frontend = workbook.worksheets.add("Frontend Work");
  title(frontend, "Frontend Priority Work", "Frontend scope is prioritized because the client experience and app flows need to be clear before backend contracts are finalized.", "C");
  setColumns(frontend, [230, 760, 120], 80);
  frontend.getRange("A4:C4").values = [["Area", "Frontend Work", "Priority"]];
  header(frontend.getRange("A4:C4"));
  frontend.getRange(`A5:C${frontendRows.length + 4}`).values = frontendRows;
  body(frontend.getRange(`A5:C${frontendRows.length + 4}`));
  frontend.getRange(`C5:C${frontendRows.length + 4}`).format.fill = colors.amber;
  for (let r = 5; r <= frontendRows.length + 4; r += 1) rowHeight(frontend, r, 70, 3);
  frontend.tables.add(`A4:C${frontendRows.length + 4}`, true, "FrontendWorkTable").style = "TableStyleMedium4";
  frontend.freezePanes.freezeRows(4);

  const backend = workbook.worksheets.add("Backend Work");
  title(backend, "Backend Side Work", "Backend scope covers APIs, role permissions, validation, files, payments, AI recognition contracts, and deployment support.", "C");
  setColumns(backend, [230, 760, 120], 80);
  backend.getRange("A4:C4").values = [["Area", "Backend Work", "Priority"]];
  header(backend.getRange("A4:C4"));
  backend.getRange(`A5:C${backendRows.length + 4}`).values = backendRows;
  body(backend.getRange(`A5:C${backendRows.length + 4}`));
  backend.getRange(`C5:C${backendRows.length + 4}`).format.fill = colors.amber;
  for (let r = 5; r <= backendRows.length + 4; r += 1) rowHeight(backend, r, 70, 3);
  backend.tables.add(`A4:C${backendRows.length + 4}`, true, "BackendWorkTable").style = "TableStyleMedium7";
  backend.freezePanes.freezeRows(4);
}

function createMilestones(workbook) {
  const sheet = workbook.worksheets.add("Payment Milestones");
  title(sheet, "Payment Milestones", "Suggested payment split for the all-inclusive package amount.", "E");
  setColumns(sheet, [150, 390, 100, 160, 420], 70);
  sheet.getRange("A4:E4").values = [["Milestone", "Deliverable", "Share", "Amount", "Payment Point"]];
  header(sheet.getRange("A4:E4"));
  sheet.getRange("A5:E7").values = milestoneRows;
  body(sheet.getRange("A5:E7"));
  for (let r = 5; r <= 7; r += 1) rowHeight(sheet, r, 70, 5);
  sheet.getRange("C9:D9").values = [["Total", packageTotalLabel]];
  sheet.getRange("C9:D9").format = {
    fill: colors.deep,
    font: { bold: true, color: colors.white },
    borders: { preset: "outside", style: "thin", color: colors.deep },
  };
  const table = sheet.tables.add("A4:E7", true, "MilestoneTable");
  table.style = "TableStyleMedium4";
  table.showFilterButton = false;
}

function createMaintenance(workbook) {
  const sheet = workbook.worksheets.add("Maintenance Scope");
  title(sheet, "Included Maintenance and Support Scope", "Maintenance is included as a support scope in this package; no separate recurring amount is shown in this quotation.", "B");
  setColumns(sheet, [260, 840], 80);
  sheet.getRange("A4:B4").values = [["Area", "Details"]];
  header(sheet.getRange("A4:B4"));
  sheet.getRange(`A5:B${maintenanceRows.length + 4}`).values = maintenanceRows;
  body(sheet.getRange(`A5:B${maintenanceRows.length + 4}`));
  sheet.getRange("A5:A7").format.fill = colors.mint;
  sheet.getRange("A8:A9").format.fill = colors.coral;
  for (let r = 5; r <= maintenanceRows.length + 4; r += 1) rowHeight(sheet, r, 82, 2);
  const table = sheet.tables.add(`A4:B${maintenanceRows.length + 4}`, true, "MaintenanceScopeTable");
  table.style = "TableStyleMedium4";
  table.showFilterButton = false;
}

function createTerms(workbook) {
  const sheet = workbook.worksheets.add("Terms");
  title(sheet, "Terms, Assumptions, and Exclusions", "Client-safe terms to keep the quoted scope clear.", "B");
  setColumns(sheet, [260, 900], 90);
  const rows = [
    ["Included", "Development for the approved next-phase features listed in this workbook."],
    ["Included", "Frontend and backend coordination for the listed features."],
    ["Included", "Focused testing and one production release support cycle for the delivered scope."],
    ["Included", "Basic maintenance support window after delivery for bugs and small stability fixes related to this phase."],
    ["Not Included", "New feature requests after approval, major redesigns, separate mobile apps, large data migration, or new modules not listed in scope."],
    ["Not Included", "Cloud bills, domain charges, app store charges, payment gateway charges, AI provider usage fees, SMS/email credits, or other third-party service fees."],
    ["Client Dependency", "Client must provide payment gateway account access, AI/provider decisions if required, content/assets, store access, and timely approvals."],
    ["Change Request", "Any major change outside this workbook will be estimated separately before development starts."],
  ];
  sheet.getRange("A4:B4").values = [["Type", "Term"]];
  header(sheet.getRange("A4:B4"));
  sheet.getRange(`A5:B${rows.length + 4}`).values = rows;
  body(sheet.getRange(`A5:B${rows.length + 4}`));
  sheet.getRange("A5:A8").format.fill = colors.mint;
  sheet.getRange("A9:A10").format.fill = colors.coral;
  sheet.getRange("A11:A12").format.fill = colors.amber;
  for (let r = 5; r <= rows.length + 4; r += 1) rowHeight(sheet, r, 66, 2);
  const table = sheet.tables.add(`A4:B${rows.length + 4}`, true, "TermsTable");
  table.style = "TableStyleMedium7";
  table.showFilterButton = true;
}

await fs.mkdir(outputDir, { recursive: true });

const workbook = Workbook.create();
createSummary(workbook);
createPackage(workbook);
createFeatures(workbook);
createWorkBreakdown(workbook);
createMilestones(workbook);
createMaintenance(workbook);
createTerms(workbook);

const inspectSummary = await workbook.inspect({
  kind: "table",
  sheetId: "Quote Summary",
  range: "A1:H15",
  include: "values,formulas",
  tableMaxRows: 20,
  tableMaxCols: 10,
  tableMaxCellChars: 140,
});
console.log("SUMMARY_CHECK");
console.log(inspectSummary.ndjson);

const errorCheck = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 200 },
  summary: "formula error scan",
});
console.log("FORMULA_ERROR_CHECK");
console.log(errorCheck.ndjson);

for (const sheetName of [
  "Quote Summary",
  "Included Package",
  "Feature Wise Scope",
  "Frontend Work",
  "Backend Work",
  "Payment Milestones",
  "Maintenance Scope",
  "Terms",
]) {
  const preview = await workbook.render({
    sheetName,
    autoCrop: "all",
    scale: 1,
    format: "png",
  });
  await fs.writeFile(
    path.join(outputDir, `${sheetName.replace(/[^A-Za-z0-9]+/g, "_").replace(/^_|_$/g, "").toLowerCase()}.png`),
    new Uint8Array(await preview.arrayBuffer()),
  );
}

const output = await SpreadsheetFile.exportXlsx(workbook);
await output.save(outputPath);
console.log(`SAVED ${outputPath}`);
