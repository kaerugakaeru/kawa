open Kawa

exception Error of string
let error s = raise (Error s)
let type_error ty_actual ty_expected =
  error (Printf.sprintf "expected %s, got %s"
           (typ_to_string ty_expected) (typ_to_string ty_actual))

module Env = Map.Make(String)
type tenv = typ Env.t

let add_env l tenv =
  List.fold_left (fun env (x, t) -> Env.add x t env) tenv l

let typecheck_prog p =
  let tenv = add_env p.globals Env.empty in

  let rec check e typ tenv =
    let typ_e = type_expr e tenv in
    if typ_e <> typ then type_error typ_e typ

  and type_expr e tenv = match e with
    | Int _  -> TInt
    | Bool _ -> TBool
    | Unop(Opp, e) -> check e TInt tenv; TInt
    | Unop(Not, e) -> check e TBool tenv; TBool
    | Binop((Add | Sub | Mul | Div | Rem), e1, e2) -> check e1 TInt tenv; check e2 TInt tenv; TInt
    | Binop((Lt | Le | Gt | Ge), e1, e2) -> check e1 TInt tenv; check e2 TInt tenv; TBool
    | Binop((And | Or), e1, e2) -> check e1 TBool tenv; check e2 TBool tenv; TBool
    | Binop((Eq | Neq), e1, e2) -> check e2 (type_expr e1 tenv) tenv; TBool
    | Get m -> type_mem_access m tenv 
    | _ -> failwith "case not implemented in type_expr"

  and type_mem_access m tenv = match m with (*On lit le type associé à m dans l'environnement*)
    |Var x ->
      (match Env.find_opt x tenv with
       |Some t -> t
       |None -> error ("variable inconnue" ^ x))
    | _ -> failwith "case not implemented in type_mem_access"
  in

  let rec check_instr i ret tenv = match i with
    | Print e -> check e TInt tenv
    | Set(m,e) -> check e (type_mem_access m tenv) tenv (*On vérifie que les la nouvelle valeur est de même type que l'ancienne ou une de ses sous-classes*)
    | If(c, s1, s2) -> (*Vérifie que c est une condition, puis que les sequences renvoie bien le type attendu*)
                       check c TBool tenv; 
                       check_seq s1 ret tenv;
                       check_seq s2 ret tenv
    |While(c, s) -> check c TBool tenv; (*Même principe*)
                    check_seq s ret tenv;
    | _ -> failwith "case not implemented in check_instr"
  and check_seq s ret tenv =
    List.iter (fun i -> check_instr i ret tenv) s
  in

  check_seq p.main TVoid tenv
