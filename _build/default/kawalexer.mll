{

  open Lexing
  open Kawaparser

  exception Error of string

  
  let h = Hashtbl.create 17 
  let _ = 
  List.iter (fun (s, k) -> Hashtbl.add h s k)
    [ "print",    PRINT;
      "main",     MAIN;
      "true", TRUE;
      "false", FALSE;
      "not", NOT
      "if", IF;
      "else", ELSE;
      "new", NEW;
      "newc", NEWC;
    ]

  let keyword_or_ident s =
    try  Hashtbl.find h s
    with Not_found -> IDENT(s)
        
}

let digit = ['0'-'9']
let number = ['-']? digit+
let alpha = ['a'-'z' 'A'-'Z']
let ident = ['a'-'z' '_'] (alpha | '_' | digit)*
  
rule token = parse
  | ['\n']            { new_line lexbuf; token lexbuf }
  | [' ' '\t' '\r']+  { token lexbuf }

  | "//" [^ '\n']* "\n"  { new_line lexbuf; token lexbuf }
  | "/*"                 { comment lexbuf; token lexbuf }

  | number as n  { INT(int_of_string n) }
  | ident as id  { keyword_or_ident id }

  | "+" {PLUS}
  | "-" {MINUS}
  | "*" {STAR}
  | "/" {DIV}
  | "%" {REM}

  | "<=" {LE}
  | "<" {LT}
  | ">" {GT}
  | ">=" {GE}
  | "==" {EQ}
  | "!=" {NEQ}

  | "&&" {AND}
  | "||" {OR}
  | "=" {ASSIGN}

  | "("  { LPAR }
  | ")"  { RPAR }
  | "{"  { BEGIN }
  | "}"  { END }
  | ";" { SEMI }
  | "." { DOT }
  | "," { COMMA }

  | _    { raise (Error ("unknown character : " ^ lexeme lexbuf)) }
  | eof  { EOF }

and comment = parse
  | "*/" { () }
  | _    { comment lexbuf }
  | eof  { raise (Error "unterminated comment") }
