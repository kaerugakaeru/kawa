open Kawa

type value =
  | VInt  of int
  | VBool of bool
  | VObj  of obj
  | Null
and obj = {
  cls:    string;
  fields: (string, value) Hashtbl.t;
}

exception Error of string
exception Return of value

(*egalite de == et != par comparaison des valeurs pour 
les constantes, et egalite physique pour les objets*)
let equal v1 v2 = match v1, v2 with
  | VInt n1,  VInt n2  -> n1 = n2
  | VBool b1, VBool b2 -> b1 = b2
  | VObj o1,  VObj o2  -> o1 == o2
  | Null,     Null     -> true
  | _ -> false

let exec_prog (p: program): unit =
  let env = Hashtbl.create 16 in
  List.iter (fun (x, _) -> Hashtbl.add env x Null) p.globals;
  
  let rec eval_call f this args =
    failwith "eval_call not implemented"

  and exec_seq s lenv =
    let rec evali e = match eval e with
      | VInt n -> n
      | _ -> assert false
    and evalb e = match eval e with
      | VBool b -> b
      | _ -> assert false
    and evalo e = match eval e with
      | VObj o -> o
      | _ -> assert false
        
    and eval (e: expr): value = match e with
      | Int n  -> VInt n
      | Bool b -> VBool b
      (* Opérateurs unaires *)
      | Unop(Opp, e) -> VInt (- (evali e))
      | Unop(Not, e) -> VBool (not (evalb e))
      (* Arithmétique : entiers -> entier *)
      | Binop((Add | Sub | Mul | Div | Rem) as op, e1, e2) ->
        let n1 = evali e1 in
        let n2 = evali e2 in
        if (op = Div || op = Rem) && n2 = 0 then
          raise (Error "division by zero");
        let f = match op with
          | Add -> ( + )
          | Sub -> ( - )
          | Mul -> ( * )
          | Div -> ( / )
          | Rem -> ( mod )
          | _ -> assert false
        in VInt (f n1 n2)
      (* Comparaisons : entiers -> booléen *)
      | Binop((Lt | Le | Gt | Ge) as op, e1, e2) ->
        let f = match op with
          | Lt -> ( < )
          | Le -> ( <= )
          | Gt -> ( > )
          | Ge -> ( >= )
          | _ -> assert false
        in VBool (f (evali e1) (evali e2))
      (* Opérateurs logiques paresseux *)
      | Binop(And, e1, e2) -> VBool (evalb e1 && evalb e2)
      | Binop(Or,  e1, e2) -> VBool (evalb e1 || evalb e2)
      (* Égalité et différence *)
      | Binop(Eq,  e1, e2) -> VBool (equal (eval e1) (eval e2))
      | Binop(Neq, e1, e2) -> VBool (not (equal (eval e1) (eval e2)))
      (*Verifie dans les variables locales, puis globales*)
      | Get(Var x) -> if Hashtbl.mem lenv x then Hashtbl.find lenv x else Hashtbl.find env x
      | _ -> failwith "case not implemented in eval"
    in
  
    let rec exec (i: instr): unit = match i with
      | Print e -> Printf.printf "%d\n" (evali e)
      | Set (Var x , e) -> let v = eval e in 
      if Hashtbl.mem lenv x then Hashtbl.replace lenv x v
      else Hashtbl.replace env x v 
      | If(c, s1, s2) -> if evalb c then exec_seq s1 else exec_seq s2
      | While (c, s) -> while evalb c do exec_seq s done
      | _ -> failwith "case not implemented in exec"
    and exec_seq s = 
      List.iter exec s
    in

    exec_seq s
  in
  
  exec_seq p.main (Hashtbl.create 1)
