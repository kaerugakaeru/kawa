{

  open Lexing
  open Kawaparser

  exception Error of string

  
  let h = Hashtbl.create 17 
  let _ = 
  List.iter (fun (s, k) -> Hashtbl.add h s k)
    [ "print",    PRINT;    (*Affichage*)
      "main",     MAIN;     (*Bloc principal du programme*)
      "true",     TRUE;
      "false",    FALSE;
      "if",       IF;
      "while",    WHILE;
      "else",     ELSE;
      "new",      NEW;      (*Création d'un objet*)
      "return",   RETURN;
      "this",     THIS;     (*Objet courant*)

      (*Variables*)
      "var",      VAR;
      "int",      TINT;
      "bool",     TBOOL;
      "void",     TVOID;
    ]

  let keyword_or_ident s =
    try  Hashtbl.find h s
    with Not_found -> IDENT(s)
        
}

let digit = ['0'-'9']
let number = ['-']? digit+        (*Un entier avec signe - facultatif, puis au moins un chiffre*)
let alpha = ['a'-'z' 'A'-'Z']
let ident = ['a'-'z' '_'] (alpha | '_' | digit)*
  
rule token = parse
  | ['\n']            { new_line lexbuf; token lexbuf }
  | [' ' '\t' '\r']+  { token lexbuf }

  | "//" [^ '\n']* "\n"  { new_line lexbuf; token lexbuf }          (*Commentaire de ligne terminé par un retour à la ligne qui est ignoré*)
  | "/*"                 { comment lexbuf; token lexbuf }

  (*Un - collé à des chiffres : même longueur que number, mais écrite avant, donc prioritaire
     lex_curr_pos recule le curseur juste après le - pour relire les chiffres ensuite*)
  | "-" digit+  { lexbuf.lex_curr_pos <- lexbuf.lex_start_pos + 1;    (*Recule aussi la position utilisée dans les messages d'erreur*)
                  lexbuf.lex_curr_p <- { lexbuf.lex_start_p with      (*Colonne : un caractère après le début du texte reconnu*)
                    pos_cnum = lexbuf.lex_start_p.pos_cnum + 1 };     (*Seul le - est renvoyé 2-1 donne INT, MINUS, INT*)
                  MINUS }
  | "//" [^ '\n']* eof  { EOF }         (*Commentaire sur la dernière ligne, sans retour à la ligne*)

  | number as n  { INT(int_of_string n) }
  | ident as id  { keyword_or_ident id }

  | ";"  { SEMI }
  | "("  { LPAR }
  | ")"  { RPAR }
  | "{"  { BEGIN }
  | "}"  { END }

  | "+"  { PLUS }
  | "-"  { MINUS }
  | "*"  { STAR }
  | "/"  { DIV }
  | "%"  { REM }

  | "<=" { LE }
  | "<"  { LT }
  | ">=" { GE }
  | ">"  { GT }
  | "==" { EQ }
  | "!=" { NEQ }

  | "!"  { NOT }
  | "&&" { AND }
  | "||" { OR }
  | "="  { ASSIGN }
  | "."  { DOT }
  | ","  { COMMA }

  | _    { raise (Error ("unknown character : " ^ lexeme lexbuf)) }
  | eof  { EOF }      (*Fin de fichier*)

and comment = parse
  | "*/" { () }           (*Fin de commentaire*)
  | '\n' { new_line lexbuf; comment lexbuf }        (* Compte aussi les lignes situées dans un commentaire *)
  | _    { comment lexbuf }       (* Ignore le caractère et continue *)
  | eof  { raise (Error "unterminated comment") }           (* Fichier terminé avant la fermeture : erreur *)

