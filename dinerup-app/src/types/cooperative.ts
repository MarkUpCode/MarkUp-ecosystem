export interface Cooperative {
  id: number;
  nombre: string;
  ciudad: string;
  provincia: string | null;
  direccion: string;
  telefono: string;
  paginaWeb: string;
  logoUrl: string;
  calificacion: number;
  sucursales?: Array<{ id: number; nombre: string; ciudad: string; provincia: string; direccion?: string | null; telefono?: string | null }>;
}
