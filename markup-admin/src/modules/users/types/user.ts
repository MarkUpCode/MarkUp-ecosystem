export type UserRole =
  | "ADMIN"
  | "CLIENT"
  | "COOPERATIVE";

export type UserStatus =
  | "ACTIVE"
  | "PENDING_ACTIVATION"
  | "DISABLED";

export interface UserListItem {
  id: number;
  email: string;
  role: UserRole;
  status: UserStatus;
  active: boolean;
  createdAt: string;
}

export interface UserStats {

  total: number;

  active: number;

  pending: number;

  disabled: number;

}

export interface UsersPageResponse {

  content: UserListItem[];

  page: number;

  size: number;

  totalElements: number;

  totalPages: number;

  first: boolean;

  last: boolean;

  stats: UserStats;

}

export interface InviteUserRequest {
  email: string;
  firstName: string;
  lastName: string;
  phone?: string;
  role: UserRole;
  cooperativaId?: number | null;
  cooperativeAccessLevel?: "COOPERATIVE_ADMIN" | "BRANCH_USER";
  branchIds?: number[];
}

export interface ChangeStatusRequest {
  active: boolean;
}
