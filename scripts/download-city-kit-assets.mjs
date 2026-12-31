import { mkdir, writeFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import path from "node:path";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const destination = path.join(root, "assets", "city-kit");
const source = "https://raw.githubusercontent.com/kayquer/kit-cidade-lowpoly/main/models";
const files = [
  "mobiliario/semaforo.glb",
  "mobiliario/ponto_onibus.glb",
  "mobiliario/banco_praca.glb",
  "mobiliario/lixeira.glb",
  "vegetacao/ipe_amarelo.glb",
  "vegetacao/buriti.glb"
];
await mkdir(destination, { recursive: true });
for (const relative of files) {
  const response = await fetch(`${source}/${relative}`);
  if (!response.ok) throw new Error(`Could not download ${relative}: HTTP ${response.status}`);
  const data = Buffer.from(await response.arrayBuffer());
  if (data.subarray(0, 4).toString("ascii") !== "glTF") throw new Error(`Invalid GLB: ${relative}`);
  if (data.length > 150 * 1024) throw new Error(`Unexpectedly large city asset: ${relative} (${data.length} bytes)`);
  const filename = path.basename(relative);
  await writeFile(path.join(destination, filename), data);
  console.log(`Downloaded CC0 city asset: ${filename} (${data.length} bytes)`);
}
