import fs from "node:fs/promises";
import path from "node:path";
import { SpreadsheetFile, Workbook } from "@oai/artifact-tool";

const outputDir = "/Users/abc_1/Desktop/green_warrior_app/outputs/next_phase_development_plan";
const outputPath = path.join(outputDir, "greenwarriors_next_phase_development_plan.xlsx");

const colors = {
  deep: "#123B35",
  green: "#1E6B4D",
  mint: "#DFF3E6",
  pale: "#F7FBF6",
  blue: "#EAF2FF",
  amber: "#FFF4D6",
  red: "#FDE8E8",
  ink: "#1F2937",
  muted: "#6B7280",
  line: "#CBD5C0",
  white: "#FFFFFF",
};

const features = [
  {
    id: "F01",
    feature: "Driver login full flow",
    include: "Select an option",
    clientPhase: "Phase 1",
    recPhase: "Phase 1",
    priority: "Critical - frontend first",
    users: "Drivers, admin",
    why: "Drivers need a secure, role-specific entry point before delivery work can be trusted in the app.",
    frontend:
      "Role-aware login entry, driver landing route, pending/blocked messages, password reset, secure session reuse, logout, and clear first-run driver profile state.",
    backend:
      "Driver account creation path, DRIVER role support in auth responses, /auth/me profile contract, password reset compatibility, role permissions, login audit events, and tests.",
    done: "A driver can sign in, land on the driver workspace, recover access, stay signed in safely, and be denied non-driver-only APIs.",
    deps: "Confirm how driver accounts are created: admin-created, invitation link, or seeded account.",
  },
  {
    id: "F02",
    feature: "Driver jobs and delivery operations",
    include: "Select an option",
    clientPhase: "Phase 1",
    recPhase: "Phase 1",
    priority: "High - frontend first",
    users: "Drivers, nurseries, admin",
    why: "Pickup and delivery actions turn matched stock requests into real operational completion.",
    frontend:
      "Job list filters, active job view, pickup action, delivery proof photo, receiver name, notes, status feedback, retry states, and profile/on-duty panel polish.",
    backend:
      "Use existing driver job endpoints, tighten state transition validation, proof photo storage, timestamping, permission checks, and event creation.",
    done: "Assigned jobs move through pickup and delivery with proof data visible to the correct users.",
    deps: "Depends on driver login and admin match/assignment flow.",
  },
  {
    id: "F03",
    feature: "AI plant image recognition",
    include: "Select an option",
    clientPhase: "Phase 1",
    recPhase: "Phase 1",
    priority: "High - frontend first",
    users: "Nurseries, admin",
    why: "Photo-based plant suggestions reduce manual typing, spelling mismatch, and category mistakes during inventory or request creation.",
    frontend:
      "Camera/gallery upload, recognition progress, confidence-ranked suggestions, manual edit before submit, error fallback, and reuse inside inventory and stock request forms.",
    backend:
      "Multipart recognition endpoint, provider/model abstraction, plant catalog mapping, confidence thresholds, result logging, manual override storage, and fallback search.",
    done: "A user can upload a plant photo, receive editable suggestions, and submit a normal inventory listing or stock request from the result.",
    deps: "Choose MVP path: hosted AI service, local model, or backend-side image matching against current plant photos.",
  },
  {
    id: "F04",
    feature: "In-app payments and paid feature access",
    include: "Select an option",
    clientPhase: "Phase 2",
    recPhase: "Phase 2",
    priority: "High - frontend first",
    users: "Nurseries, admin",
    why: "Payments allow selected app capabilities to become paid features without manual collection and follow-up.",
    frontend:
      "Plan/pricing screen, feature lock states, checkout start, payment result screen, receipt/history view, entitlement status, and helpful failed-payment recovery.",
    backend:
      "Payment provider decision, checkout/payment intent APIs, webhook verification, entitlement table, idempotency keys, receipts, refunds/cancel states, and audit log.",
    done: "A user can start payment in the app, return with a clear result, and see unlocked features based on server-confirmed entitlement.",
    deps: "Confirm paid items, pricing, billing model, and mobile store/payment policy before implementation.",
  },
  {
    id: "F05",
    feature: "Nursery inventory listing improvements",
    include: "Select an option",
    clientPhase: "Phase 1",
    recPhase: "Phase 1",
    priority: "High - frontend first",
    users: "Nurseries, admin",
    why: "Better inventory capture improves stock quality, admin review, and matching accuracy.",
    frontend:
      "Create/edit listing form polish, multi-photo picker, draft validation, AI-assisted autofill, category chips, price/quantity inputs, and upload progress.",
    backend:
      "Inventory validation, photo limits, listing approval status, suggestion refresh, consistent DTOs, and safer update behavior when photos are replaced.",
    done: "Nurseries can add and edit complete plant listings with photos, validation, and clear approval status.",
    deps: "Can share recognition result DTO with AI plant recognition feature.",
  },
  {
    id: "F06",
    feature: "Stock request and matching journey",
    include: "Select an option",
    clientPhase: "Phase 1",
    recPhase: "Phase 1",
    priority: "High - frontend first",
    users: "Nurseries, admin, drivers",
    why: "The request-to-match flow is the core marketplace journey and needs to feel predictable end to end.",
    frontend:
      "Request creation, AI photo assistance, suggestion picker, request detail, status timeline, match review, confirm received, and issue reporting.",
    backend:
      "Stock request APIs, match APIs, request events, driver job creation from approved match, validation, and role-specific response fields.",
    done: "A nursery can request stock, admin can match it, driver can deliver, and the requesting nursery can confirm or report an issue.",
    deps: "Depends on admin control center and driver operations for full completion.",
  },
  {
    id: "F07",
    feature: "Admin control center and approvals",
    include: "Select an option",
    clientPhase: "Phase 1",
    recPhase: "Phase 1",
    priority: "High - frontend first",
    users: "Admin",
    why: "Admins need one reliable place to approve accounts, review listings, create matches, and assign delivery work.",
    frontend:
      "Dashboard filters, nursery detail, plant detail, approve/reject reasons, match candidate finder, driver assignment UI, and activity history.",
    backend:
      "Admin endpoints for approvals, listing decisions, match transactions, driver assignment, reason capture, and audit/event records.",
    done: "Admin can approve/reject, inspect evidence, match stock requests, and trigger driver work from the same workflow.",
    deps: "Driver account list and assignment rules must be confirmed.",
  },
  {
    id: "F08",
    feature: "Notifications and reminders",
    include: "Select an option",
    clientPhase: "Phase 2",
    recPhase: "Phase 2",
    priority: "Medium",
    users: "Nurseries, drivers, admin",
    why: "Timely reminders reduce missed approvals, pickups, delivery confirmations, and payment actions.",
    frontend:
      "Notification permission prompt, in-app notification center, badges, deep links to request/job/payment detail, and read/unread states.",
    backend:
      "Notification table, event triggers, templates, push/email provider integration, delivery status, and user preference fields.",
    done: "Important account, request, delivery, and payment events create visible notifications with working deep links.",
    deps: "Requires notification provider decision and mobile app configuration.",
  },
  {
    id: "F09",
    feature: "Profile, settings, and support",
    include: "Select an option",
    clientPhase: "Phase 2",
    recPhase: "Phase 2",
    priority: "Medium - frontend first",
    users: "Nurseries, drivers, admin",
    why: "Profile and support tools reduce manual support work and make account state clearer to users.",
    frontend:
      "Profile edit, language/settings review, password/security actions, support request form, FAQ/contact section, and account status display.",
    backend:
      "Profile update endpoints, field-level validation, support ticket/contact endpoint, password/security hooks, and permission checks.",
    done: "Users can review and update allowed profile details and contact support without leaving the app.",
    deps: "Confirm which profile fields each role may edit.",
  },
  {
    id: "F10",
    feature: "Reporting, receipts, and operational history",
    include: "Select an option",
    clientPhase: "Phase 3",
    recPhase: "Phase 3",
    priority: "Medium",
    users: "Admin, nurseries",
    why: "A clean history helps teams review completed requests, payments, inventory actions, and delivery outcomes.",
    frontend:
      "Admin reports, nursery history, payment receipts, filters, export buttons, and readable empty states.",
    backend:
      "Read-only reporting endpoints, receipt lookup, export generation, date filters, and permission-scoped history queries.",
    done: "Users can review past operational and payment activity with clear filters and exportable records.",
    deps: "Best after payments and delivery event tracking are stable.",
  },
];

const frontendRows = [
  ["F01", "Routing/Auth", "Driver role entry and route protection", "Critical", "Drivers must arrive at the correct workspace after login.", "Login as DRIVER lands on driver page; non-driver routes are blocked."],
  ["F01", "Presentation", "Driver login, pending, blocked, and recovery screens", "Critical", "A complete flow avoids dead ends when account status changes.", "Screens show precise state and actions for password reset or logout."],
  ["F01", "State/ViewModel", "Auth state transitions and session expiry handling", "High", "The UI should recover cleanly from expired or invalid tokens.", "Expired session returns to auth flow with a clear message."],
  ["F02", "Presentation", "Driver job list, filters, active job detail, and profile/on-duty tab", "High", "Drivers need fast task scanning while on the move.", "Jobs are grouped and actions are reachable without extra navigation."],
  ["F02", "Data/UI", "Proof photo capture and upload progress", "High", "Delivery proof needs confidence and visible feedback.", "Camera/gallery flow uploads proof and shows success/failure states."],
  ["F03", "Presentation", "Plant recognition upload and result picker", "High", "Users need to trust and edit AI suggestions before saving.", "Top suggestions show confidence and manual edit path."],
  ["F03", "Integration", "Reuse recognition results in inventory and request forms", "High", "The AI feature is useful only if it reduces actual form effort.", "Recognized plant name/category/spec prefill editable fields."],
  ["F04", "Presentation", "Pricing, feature lock, checkout, and payment result screens", "High", "Payment must feel understandable before money changes hands.", "User sees plan, price, result, and unlocked status."],
  ["F04", "State/Data", "Entitlement-aware UI and receipt/history view", "High", "Features should unlock only after server confirmation.", "Paid feature state reflects backend entitlement, not local assumptions."],
  ["F05", "Presentation", "Inventory create/edit polish with multi-photo support", "High", "Better listing inputs improve data quality and approval speed.", "Form validates quantity, category, price, and photos before submit."],
  ["F06", "Presentation", "Stock request detail and status timeline", "High", "Users need to understand where a request stands.", "Timeline shows submitted, review, matched, delivery, completed, or issue state."],
  ["F07", "Presentation", "Admin dashboard filters, detail pages, and approval actions", "High", "Admin decisions need context and low-friction controls.", "Admin can review evidence and submit approve/reject/match actions."],
  ["F08", "Presentation", "Notification center and deep links", "Medium", "Events are easier to act on from a single list.", "Notification tap opens related job, request, account, or payment detail."],
  ["F09", "Presentation", "Profile, settings, and support surfaces", "Medium", "Users need self-service account clarity.", "Editable fields are role-specific and validation messages are clear."],
  ["F10", "Presentation", "History dashboards, filters, and exports", "Medium", "Readable history helps review completed work.", "Filters work and exports reflect the visible results."],
];

const backendRows = [
  ["F01", "Auth/Security", "Complete driver account lifecycle and DRIVER role contract", "/api/v1/auth/login, /api/v1/auth/me", "Driver access depends on reliable role and account status data.", "Auth responses include role/status and tests cover driver login."],
  ["F01", "Admin/Auth", "Driver invite or admin-created account flow", "New admin driver account endpoint or agreed seed flow", "A login flow needs a controlled way to create driver accounts.", "Admin can create or invite a driver without database editing."],
  ["F02", "Driver API", "Validate pickup and delivery state transitions", "/api/v1/driver/jobs/{id}/mark-picked-up, /confirm-delivery", "Invalid status changes would confuse request timelines.", "Only allowed transitions succeed and events are written."],
  ["F02", "Files", "Store delivery proof photos with secure access", "Multipart proofPhoto upload", "Delivery proof must be visible to authorized roles only.", "Stored proof returns a valid, protected URL in job/request detail."],
  ["F03", "AI Service", "Create plant recognition endpoint with swappable provider", "POST /api/v1/plants/recognize", "The app needs a stable contract even if the ML provider changes.", "Endpoint returns ranked suggestions, confidence, and fallback reason."],
  ["F03", "Data", "Persist recognition result and manual override metadata", "Recognition result DTO linked to submitted listing/request", "Manual correction improves review and later tuning decisions.", "Submitted records retain AI suggestion and final user selection."],
  ["F04", "Payments", "Create checkout/payment intent API and entitlement model", "POST /api/v1/payments/checkout, GET /api/v1/payments/entitlements", "Paid features need server-confirmed access control.", "Entitlements update only after verified payment events."],
  ["F04", "Payments", "Webhook verification, idempotency, receipts, and refunds/cancel state", "POST /api/v1/payments/webhook", "Payment state must remain consistent after redirects or retries.", "Duplicate webhook events do not duplicate entitlement or receipt records."],
  ["F05", "Inventory", "Tighten listing validation and photo replacement behavior", "/api/v1/nursery/inventory", "Clean listing data improves matching and admin review.", "Updates preserve/replace photos intentionally and validate core fields."],
  ["F06", "Requests/Matching", "Link request events, matches, and driver job generation", "Nursery/admin/driver stock endpoints", "The main operational flow needs consistent status history.", "Each action produces the expected next state and timeline entry."],
  ["F07", "Admin API", "Admin approval, reject reason, match, and driver assignment endpoints", "/api/v1/admin/*", "Admins need server-enforced decisions and audit history.", "Unauthorized actions fail and valid decisions update related records."],
  ["F08", "Notifications", "Event-driven notification records and delivery provider integration", "Notification list and mark-read endpoints", "Users should be alerted when action is needed.", "Events create notifications and deep-link targets are valid."],
  ["F09", "Profile/Support", "Role-scoped profile update and support request endpoints", "Profile and support APIs", "Self-service needs safe server-side validation.", "Only allowed fields can be changed per role."],
  ["F10", "Reporting", "Read-only reporting and export endpoints", "Reports/history APIs", "History screens need consistent source data.", "Reports respect filters and role permissions."],
];

const dependencyRows = [
  ["Driver login full flow", "Driver account creation method", "Unclear creation flow can delay login testing.", "Decide admin-created driver accounts or invite links before implementation.", "Phase 1"],
  ["AI plant image recognition", "ML/provider choice", "Provider choice affects cost, latency, and result format.", "Start with a stable backend DTO and make the provider replaceable.", "Phase 1"],
  ["AI plant image recognition", "Plant catalog and sample images", "Recognition quality depends on known plant names/categories.", "Use existing plant photos for MVP matching while collecting corrections.", "Phase 1"],
  ["Payments", "Billing model and provider policy", "Wrong payment path can require rework.", "Confirm paid item type, price, and mobile payment rules before build.", "Phase 2"],
  ["Payments", "Webhook hosting and secrets", "Payment state can be wrong if callbacks are not verified.", "Use server-side webhooks, idempotency keys, and environment config.", "Phase 2"],
  ["Notifications", "Push/email provider", "Notifications cannot be verified without provider credentials.", "Implement in-app notification records first, then add push/email delivery.", "Phase 2"],
  ["Admin control center", "Decision permissions", "Admin actions need clear allowed roles and reasons.", "Define approve/reject/match/assign permissions and audit fields.", "Phase 1"],
  ["Reporting", "Report definitions", "Different teams may expect different totals.", "Define report filters and columns before export screens.", "Phase 3"],
];

function setColumns(sheet, widths, maxRows = 120) {
  widths.forEach((width, index) => {
    sheet.getRangeByIndexes(0, index, maxRows, 1).format.columnWidthPx = width;
  });
}

function setRowHeight(sheet, rowNumber, heightPx, colCount = 12) {
  sheet.getRangeByIndexes(rowNumber - 1, 0, 1, colCount).format.rowHeightPx = heightPx;
}

function mergeValue(sheet, rangeAddress, value, options = {}) {
  const range = sheet.getRange(rangeAddress);
  range.merge();
  range.values = [[value]];
  if (options.fill) range.format.fill = options.fill;
  if (options.font) range.format.font = options.font;
  if (options.wrap !== false) range.format.wrapText = true;
  if (options.border) range.format.borders = options.border;
  return range;
}

function styleTitle(sheet, title, subtitle, lastCol = "K") {
  sheet.showGridLines = false;
  mergeValue(sheet, `A1:${lastCol}1`, title, {
    fill: colors.deep,
    font: { bold: true, color: colors.white, size: 18 },
  });
  mergeValue(sheet, `A2:${lastCol}2`, subtitle, {
    fill: colors.green,
    font: { color: colors.white, size: 11 },
  });
  setRowHeight(sheet, 1, 34, 12);
  setRowHeight(sheet, 2, 42, 12);
}

function styleHeader(range, fill = colors.green) {
  range.format.fill = fill;
  range.format.font = { bold: true, color: colors.white };
  range.format.wrapText = true;
  range.format.borders = { preset: "outside", style: "thin", color: colors.deep };
}

function styleBody(range) {
  range.format.fill = colors.pale;
  range.format.font = { color: colors.ink };
  range.format.wrapText = true;
  range.format.borders = {
    insideHorizontal: { style: "thin", color: colors.line },
    insideVertical: { style: "thin", color: colors.line },
    bottom: { style: "thin", color: colors.line },
  };
}

function addKpi(sheet, rangeTop, label, formula, fill) {
  const [start, end] = rangeTop.split(":");
  const startCol = start.match(/[A-Z]+/)[0];
  const startRow = Number(start.match(/\d+/)[0]);
  const endCol = end.match(/[A-Z]+/)[0];
  mergeValue(sheet, `${startCol}${startRow}:${endCol}${startRow}`, label, {
    fill,
    font: { bold: true, color: colors.deep },
    border: { preset: "outside", style: "thin", color: colors.line },
  });
  const valueRow = startRow + 1;
  mergeValue(sheet, `${startCol}${valueRow}:${endCol}${valueRow + 1}`, "", {
    fill: colors.white,
    font: { bold: true, color: colors.deep, size: 20 },
    border: { preset: "outside", style: "thin", color: colors.line },
  });
  sheet.getRange(`${startCol}${valueRow}`).formulas = [[formula]];
}

function createClientSelector(workbook) {
  const sheet = workbook.worksheets.add("Client Selector");
  styleTitle(
    sheet,
    "GreenWarriors Next Phase Development Plan",
    "Client can edit Include? and Client Phase columns to select which features should enter the next development phase.",
    "K",
  );
  setColumns(sheet, [58, 220, 92, 118, 108, 128, 330, 380, 360, 320, 250], 80);

  addKpi(sheet, "A4:B4", "Selected features", '=COUNTIF($C$12:$C$21,"Yes")', colors.mint);
  addKpi(sheet, "C4:D4", "Phase 1 selected", '=COUNTIFS($C$12:$C$21,"Yes",$D$12:$D$21,"Phase 1")', colors.blue);
  addKpi(sheet, "E4:F4", "Phase 2 selected", '=COUNTIFS($C$12:$C$21,"Yes",$D$12:$D$21,"Phase 2")', colors.amber);
  addKpi(sheet, "G4:H4", "Phase 3 selected", '=COUNTIFS($C$12:$C$21,"Yes",$D$12:$D$21,"Phase 3")', colors.mint);
  addKpi(sheet, "I4:K4", "Pending decision", '=COUNTIF($C$12:$C$21,"Select an option")', colors.red);
  setRowHeight(sheet, 4, 28, 11);
  setRowHeight(sheet, 5, 46, 11);
  setRowHeight(sheet, 6, 46, 11);

  mergeValue(sheet, "A8:K8", "Selection guide: Include? starts as Select an option. Change it to Yes or No, then choose Phase 1, Phase 2, Phase 3, or Backlog. The top cards update from those editable columns.", {
    fill: colors.white,
    font: { color: colors.ink, bold: true },
    border: { preset: "outside", style: "thin", color: colors.line },
  });
  setRowHeight(sheet, 8, 36, 11);

  const headers = [
    "ID",
    "Feature",
    "Include?",
    "Client Phase",
    "Recommended Phase",
    "Priority",
    "Why this is needed",
    "Frontend scope - priority",
    "Backend side changes",
    "Done when",
    "Dependencies / decision needed",
  ];
  sheet.getRange("A11:K11").values = [headers];
  styleHeader(sheet.getRange("A11:K11"), colors.deep);

  sheet.getRange("A12:K21").values = features.map((f) => [
    f.id,
    f.feature,
    f.include,
    f.clientPhase,
    f.recPhase,
    f.priority,
    f.why,
    f.frontend,
    f.backend,
    f.done,
    f.deps,
  ]);
  styleBody(sheet.getRange("A12:K21"));
  sheet.getRange("C12:C21").dataValidation = {
    rule: { type: "list", values: ["Select an option", "Yes", "No"] },
  };
  sheet.getRange("D12:D21").dataValidation = {
    rule: { type: "list", values: ["Phase 1", "Phase 2", "Phase 3", "Backlog"] },
  };
  sheet.getRange("C12:C21").format.fill = colors.mint;
  sheet.getRange("D12:D21").format.fill = colors.blue;
  sheet.getRange("E12:F21").format.fill = colors.amber;
  for (let row = 12; row <= 21; row += 1) {
    setRowHeight(sheet, row, 108, 11);
  }
  sheet.freezePanes.freezeRows(11);
  const table = sheet.tables.add("A11:K21", true, "ClientFeatureMatrix");
  table.style = "TableStyleMedium4";
  table.showFilterButton = true;
}

function createFeatureDetails(workbook) {
  const sheet = workbook.worksheets.add("Feature Details");
  styleTitle(
    sheet,
    "Feature Wise Explanation",
    "Detailed reason, frontend priority, backend contract, and acceptance notes for each proposed development item.",
    "H",
  );
  setColumns(sheet, [58, 220, 120, 310, 420, 390, 320, 240], 90);
  const headers = [
    "ID",
    "Feature",
    "Main users",
    "Why needed",
    "Frontend deliverables",
    "Backend deliverables",
    "Acceptance / output",
    "Client decision note",
  ];
  sheet.getRange("A4:H4").values = [headers];
  styleHeader(sheet.getRange("A4:H4"), colors.deep);
  sheet.getRange("A5:H14").values = features.map((f) => [
    f.id,
    f.feature,
    f.users,
    f.why,
    f.frontend,
    f.backend,
    f.done,
    "Use Client Selector sheet to mark Include? and phase.",
  ]);
  styleBody(sheet.getRange("A5:H14"));
  for (let row = 5; row <= 14; row += 1) {
    setRowHeight(sheet, row, 118, 8);
  }
  sheet.freezePanes.freezeRows(4);
  const table = sheet.tables.add("A4:H14", true, "FeatureDetails");
  table.style = "TableStyleMedium7";
  table.showFilterButton = true;
}

function createFrontendScope(workbook) {
  const sheet = workbook.worksheets.add("Frontend Scope");
  styleTitle(
    sheet,
    "Frontend Scope - Priority Work",
    "Frontend is treated as the planning priority: screens, state, routes, repositories, and tests should be planned before backend tickets are finalized.",
    "F",
  );
  setColumns(sheet, [58, 132, 360, 100, 340, 330], 80);
  const headers = ["Feature ID", "Frontend layer", "Frontend work item", "Priority", "Why needed", "Acceptance check"];
  sheet.getRange("A4:F4").values = [headers];
  styleHeader(sheet.getRange("A4:F4"), colors.deep);
  sheet.getRange(`A5:F${frontendRows.length + 4}`).values = frontendRows;
  styleBody(sheet.getRange(`A5:F${frontendRows.length + 4}`));
  for (let row = 5; row <= frontendRows.length + 4; row += 1) {
    setRowHeight(sheet, row, 84, 6);
  }
  sheet.getRange(`D5:D${frontendRows.length + 4}`).format.fill = colors.amber;
  sheet.freezePanes.freezeRows(4);
  const table = sheet.tables.add(`A4:F${frontendRows.length + 4}`, true, "FrontendWorkItems");
  table.style = "TableStyleMedium4";
  table.showFilterButton = true;
}

function createBackendScope(workbook) {
  const sheet = workbook.worksheets.add("Backend Scope");
  styleTitle(
    sheet,
    "Backend Scope - API, Data, Security",
    "Backend work is listed by feature and kept focused on API contracts, permissions, validation, persistence, files, payments, and tests.",
    "F",
  );
  setColumns(sheet, [58, 132, 390, 310, 350, 330], 80);
  const headers = ["Feature ID", "Backend layer", "Backend change", "API / contract", "Why needed", "Acceptance check"];
  sheet.getRange("A4:F4").values = [headers];
  styleHeader(sheet.getRange("A4:F4"), colors.deep);
  sheet.getRange(`A5:F${backendRows.length + 4}`).values = backendRows;
  styleBody(sheet.getRange(`A5:F${backendRows.length + 4}`));
  for (let row = 5; row <= backendRows.length + 4; row += 1) {
    setRowHeight(sheet, row, 88, 6);
  }
  sheet.getRange(`B5:B${backendRows.length + 4}`).format.fill = colors.blue;
  sheet.freezePanes.freezeRows(4);
  const table = sheet.tables.add(`A4:F${backendRows.length + 4}`, true, "BackendWorkItems");
  table.style = "TableStyleMedium7";
  table.showFilterButton = true;
}

function createDependencies(workbook) {
  const sheet = workbook.worksheets.add("Dependencies & Risks");
  styleTitle(
    sheet,
    "Dependencies, Decisions, and Risks",
    "Planning notes for client decisions, cross-feature dependencies, and implementation safeguards.",
    "E",
  );
  setColumns(sheet, [240, 260, 360, 390, 110], 70);

  const headers = ["Feature", "Decision / dependency", "Risk if unresolved", "Suggested mitigation", "Phase impact"];
  sheet.getRange("A4:E4").values = [headers];
  styleHeader(sheet.getRange("A4:E4"), colors.deep);
  sheet.getRange(`A5:E${dependencyRows.length + 4}`).values = dependencyRows;
  styleBody(sheet.getRange(`A5:E${dependencyRows.length + 4}`));
  for (let row = 5; row <= dependencyRows.length + 4; row += 1) {
    setRowHeight(sheet, row, 82, 5);
  }

  const start = dependencyRows.length + 7;
  mergeValue(sheet, `A${start}:E${start}`, "Local source context reviewed", {
    fill: colors.green,
    font: { bold: true, color: colors.white },
  });
  sheet.getRange(`A${start + 1}:E${start + 5}`).values = [
    ["Frontend architecture", "docs/ARCHITECTURE.md", "Feature-first layers, Riverpod, central GoRouter, central API client.", "", ""],
    ["Existing frontend features", "lib/features/auth, driver_jobs, stock_exchange, admin_accounts", "Auth, driver jobs, nursery stock exchange, and admin workflows already exist as feature slices.", "", ""],
    ["Backend auth/driver APIs", "AuthController, DriverStockController", "Auth login/me and driver job endpoints already exist and should be extended carefully.", "", ""],
    ["Backend stock service", "StockExchangeService and migrations", "Inventory, stock request, matching, photos, request events, and driver jobs are already represented.", "", ""],
    ["Completion standard", "App AGENTS.md checklist", "Format, analyze, tests, and architecture verification should be run for implementation tasks.", "", ""],
  ];
  styleBody(sheet.getRange(`A${start + 1}:E${start + 5}`));
  for (let row = start + 1; row <= start + 5; row += 1) {
    setRowHeight(sheet, row, 64, 5);
  }
  sheet.freezePanes.freezeRows(4);
  const table = sheet.tables.add(`A4:E${dependencyRows.length + 4}`, true, "DependencyRisks");
  table.style = "TableStyleMedium4";
  table.showFilterButton = true;
}

await fs.mkdir(outputDir, { recursive: true });

const workbook = Workbook.create();
createClientSelector(workbook);
createFeatureDetails(workbook);
createFrontendScope(workbook);
createBackendScope(workbook);
createDependencies(workbook);

const selectorCheck = await workbook.inspect({
  kind: "table",
  sheetId: "Client Selector",
  range: "A1:K21",
  include: "values,formulas",
  tableMaxRows: 24,
  tableMaxCols: 12,
  tableMaxCellChars: 120,
});
console.log("CLIENT_SELECTOR_CHECK");
console.log(selectorCheck.ndjson);

const errorCheck = await workbook.inspect({
  kind: "match",
  searchTerm: "#REF!|#DIV/0!|#VALUE!|#NAME\\?|#N/A",
  options: { useRegex: true, maxResults: 200 },
  summary: "final formula error scan",
});
console.log("FORMULA_ERROR_CHECK");
console.log(errorCheck.ndjson);

for (const sheetName of [
  "Client Selector",
  "Feature Details",
  "Frontend Scope",
  "Backend Scope",
  "Dependencies & Risks",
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
