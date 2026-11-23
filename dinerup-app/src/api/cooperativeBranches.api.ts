import { httpClient } from "./httpClient";

export type CooperativeBranch = { id: number; nombre: string; ciudad: string; provincia: string; direccion?: string | null; telefono?: string | null };
export type CooperativeBranchInput = Omit<CooperativeBranch, "id">;

export const getCooperativeBranches = () => httpClient<CooperativeBranch[]>("/api/credits/cooperative/me/branches");
export const createCooperativeBranch = (branch: CooperativeBranchInput) => httpClient<CooperativeBranch>("/api/credits/cooperative/me/branches", { method: "POST", body: branch });
export const updateCooperativeBranch = (id: number, branch: CooperativeBranchInput) => httpClient<CooperativeBranch>(`/api/credits/cooperative/me/branches/${id}`, { method: "PUT", body: branch });
export const deleteCooperativeBranch = (id: number) => httpClient<void>(`/api/credits/cooperative/me/branches/${id}`, { method: "DELETE" });
