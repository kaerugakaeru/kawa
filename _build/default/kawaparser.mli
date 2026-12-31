
(* The type of tokens. *)

type token = 
  | WHILE
  | VAR
  | TVOID
  | TRUE
  | TINT
  | THIS
  | TBOOL
  | STAR
  | SEMI
  | RPAR
  | RETURN
  | REM
  | PRINT
  | PLUS
  | OR
  | NOT
  | NEW
  | NEQ
  | MINUS
  | MAIN
  | LT
  | LPAR
  | LE
  | INT of (int)
  | IF
  | IDENT of (string)
  | GT
  | GE
  | FALSE
  | EQ
  | EOF
  | END
  | ELSE
  | DOT
  | DIV
  | COMMA
  | BEGIN
  | ASSIGN
  | AND

(* This exception is raised by the monolithic API functions. *)

exception Error

(* The monolithic API. *)

val program: (Lexing.lexbuf -> token) -> Lexing.lexbuf -> (Kawa.program)
