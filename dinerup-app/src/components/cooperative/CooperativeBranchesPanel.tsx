import { useEffect, useState } from "react";
import { Building2, Plus, Trash2 } from "lucide-react";
import { createCooperativeBranch, deleteCooperativeBranch, getCooperativeBranches, updateCooperativeBranch, type CooperativeBranch, type CooperativeBranchInput } from "../../api/cooperativeBranches.api";

const empty: CooperativeBranchInput = { nombre: "", ciudad: "", provincia: "", direccion: "", telefono: "" };
const input = "w-full rounded-xl border border-slate-200 px-3 py-2 text-sm";

export default function CooperativeBranchesPanel() {
  const [branches, setBranches] = useState<CooperativeBranch[]>([]);
  const [form, setForm] = useState<CooperativeBranchInput>(empty);
  const [editing, setEditing] = useState<number | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const load = async () => setBranches(await getCooperativeBranches());
  useEffect(() => { void load().catch(() => setError("No se pudieron cargar las sucursales.")); }, []);
  const save = async (event: React.FormEvent) => {
    event.preventDefault(); setBusy(true); setError("");
    try { if (editing == null) await createCooperativeBranch(form); else await updateCooperativeBranch(editing, form); setForm(empty); setEditing(null); await load(); }
    catch { setError("No se pudo guardar la sucursal."); } finally { setBusy(false); }
  };
  const edit = (branch: CooperativeBranch) => { setEditing(branch.id); setForm({ nombre: branch.nombre, ciudad: branch.ciudad, provincia: branch.provincia, direccion: branch.direccion, telefono: branch.telefono }); };
  const remove = async (branch: CooperativeBranch) => { setError(""); try { await deleteCooperativeBranch(branch.id); await load(); } catch { setError("No se pudo eliminar la sucursal."); } };
  return <section><p className="text-xs font-bold uppercase tracking-[0.16em] text-slate-400">Organización</p><h2 className="mt-1 text-2xl font-extrabold text-[#0b214c]">Sucursales</h2><div className="mt-6 grid gap-5 lg:grid-cols-[1fr_360px]">
    <div className="space-y-3">{branches.map((branch) => <article key={branch.id} className="flex items-center justify-between rounded-2xl border border-slate-200 bg-white p-4 shadow-sm"><div className="flex items-center gap-3"><div className="rounded-xl bg-sky-50 p-3 text-sky-700"><Building2 /></div><div><h3 className="font-bold">{branch.nombre}</h3><p className="text-sm text-slate-500">{branch.ciudad}, {branch.provincia}{branch.direccion ? ` · ${branch.direccion}` : ""}</p></div></div><div className="flex gap-2"><button className="rounded-lg border px-3 py-2 text-sm" onClick={() => edit(branch)}>Editar</button><button aria-label={`Eliminar ${branch.nombre}`} className="rounded-lg border px-3 py-2 text-red-600" onClick={() => void remove(branch)}><Trash2 size={16} /></button></div></article>)}{branches.length === 0 && <p className="rounded-xl bg-white p-5 text-sm text-slate-500">Aún no hay sucursales registradas.</p>}</div>
    <form onSubmit={save} className="h-fit space-y-3 rounded-2xl border border-slate-200 bg-white p-5 shadow-sm"><h3 className="font-bold">{editing == null ? "Agregar sucursal" : "Editar sucursal"}</h3>{([ ["nombre", "Nombre"], ["ciudad", "Ciudad"], ["provincia", "Provincia"], ["direccion", "Dirección"], ["telefono", "Teléfono"] ] as const).map(([key, label]) => <label key={key} className="block text-sm text-slate-600">{label}<input required={key !== "direccion" && key !== "telefono"} className={input} value={form[key] ?? ""} onChange={(e) => setForm((current) => ({ ...current, [key]: e.target.value }))} /></label>)}{error && <p role="alert" className="text-sm text-red-600">{error}</p>}<button disabled={busy} className="flex w-full items-center justify-center gap-2 rounded-xl bg-[#1261a0] px-4 py-3 font-semibold text-white disabled:opacity-50"><Plus size={17} />{busy ? "Guardando…" : "Guardar sucursal"}</button>{editing != null && <button type="button" onClick={() => { setEditing(null); setForm(empty); }} className="w-full text-sm text-slate-500">Cancelar edición</button>}</form>
  </div></section>;
}
