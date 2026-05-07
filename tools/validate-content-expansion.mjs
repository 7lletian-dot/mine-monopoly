import fs from "node:fs";
import path from "node:path";

const root = process.cwd();
const sqlPath = path.join(root, "docs", "content", "sql", "2026-04-29-content-expansion.sql");
const characterDocPath = path.join(root, "docs", "content", "character-expansion.md");
const cardDocPath = path.join(root, "docs", "content", "card-expansion.md");
const mapDocPath = path.join(root, "docs", "content", "map-sweet-mine-town.md");
const serverRolesPath = path.join(root, "monopoly-server", "public", "roles");

const failures = [];

function fail(message) {
	failures.push(message);
}

function readRequired(filePath) {
	if (!fs.existsSync(filePath)) {
		fail(`Missing required file: ${path.relative(root, filePath)}`);
		return "";
	}
	return fs.readFileSync(filePath, "utf8");
}

const sql = readRequired(sqlPath);
const characterDoc = readRequired(characterDocPath);
const cardDoc = readRequired(cardDocPath);
const mapDoc = readRequired(mapDocPath);

for (const roleName of ["皮皮", "33", "77"]) {
	if (!sql.includes(`'${roleName}'`)) fail(`SQL does not seed role ${roleName}`);
	if (!characterDoc.includes(roleName)) fail(`Character doc does not describe ${roleName}`);
}

for (const roleFileName of ["33", "77", "pipi"]) {
	for (const extension of ["json", "atlas", "png"]) {
		const assetPath = path.join(serverRolesPath, roleFileName, `${roleFileName}.${extension}`);
		if (!fs.existsSync(assetPath)) {
			fail(`Missing imported role asset: ${path.relative(root, assetPath)}`);
		}
	}
	if (!sql.includes(`'/static/roles/${roleFileName}'`)) {
		fail(`SQL does not point ${roleFileName} at imported local role assets`);
	}
	if (!sql.includes(`'${roleFileName}'`)) {
		fail(`SQL does not use imported role fileName ${roleFileName}`);
	}
}

for (const columnName of ["description", "portraitUrl"]) {
	if (!sql.includes(columnName)) fail(`SQL does not include role display column ${columnName}`);
}

for (const forbidden of ["passiveKey", "passiveName", "passiveDescription"]) {
	if (sql.includes(forbidden) || characterDoc.includes(forbidden)) {
		fail(`Content-only expansion must not introduce gameplay passive field ${forbidden}`);
	}
}

const seededCardCount = (sql.match(/INSERT INTO chance_card/g) || []).length;
if (seededCardCount < 8) fail(`Expected at least 8 new chance cards, found ${seededCardCount}`);

const expectedScaleAmounts = ["800", "1000", "1200", "1500", "2000", "2500", "3000"];
if (!expectedScaleAmounts.some((amount) => cardDoc.includes(amount) || sql.includes(amount))) {
	fail("New card pack should use current-version money scale, not only tiny PRD values");
}

if (!sql.includes("'甜甜矿镇'")) fail("SQL does not seed the 甜甜矿镇 map");
for (let index = 0; index < 44; index += 1) {
	const tileId = `sweet-mine-${String(index).padStart(2, "0")}`;
	if (!sql.includes(tileId)) fail(`SQL does not include map tile ${tileId}`);
}

if (!/44\s*格/.test(mapDoc)) fail("Map doc should state that the new map has 44 tiles");

if (failures.length) {
	console.error("Content expansion validation failed:");
	for (const failure of failures) console.error(`- ${failure}`);
	process.exit(1);
}

console.log("Content expansion validation passed.");
