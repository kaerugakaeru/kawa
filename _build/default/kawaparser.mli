
(* The type of tokens. *)

type token = 
  | U_MINUS
  | TRUE
  | STAR
  | SEMI
  | RPAR
  | PRINT
  | PLUS
  | MINUS
  | MAIN
  | LT
  | LPAR
  | LE
  | INT of (int)
  | IDENT of (string)
  | FALSE
  | EOF
  | END
  | DIV
  | BEGIN

(* This exception is raised by the monolithic API functions. *)

exception Error

(* The monolithic API. *)

val program: (Lexing.lexbuf -> token) -> Lexing.lexbuf -> (Kawa.program)
