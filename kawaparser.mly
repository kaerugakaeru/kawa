%{

  open Lexing
  open Kawa

%}

%token <int> INT
%token TRUE FALSE
%token PLUS MINUS U_MINUS STAR DIV LE LT LG REM(*Reste division*) ASSIGN EQ(*egalite*) 
%token <string> IDENT
%token MAIN
%token LPAR RPAR BEGIN END SEMI
%token PRINT
%token EOF

%left LT LE LG REM
%left PLUS MINUS
%left STAR DIV
%nonassoc U_MINUS

%start program
%type <Kawa.program> program

%%

program:
| MAIN BEGIN main=list(instruction) END EOF
    { {classes=[]; globals=[]; main} }
;

instruction:
| PRINT LPAR e=expression RPAR SEMI { Print(e) }
|x=ident EQ e=expression SEMI {Set(Var x, e)}
|IF LPAR e=expression RPAR BEGIN s1=list(instruction) END ELSE BEGIN s2=list(instruction) END {If(e, s1, s2)}
;
%inline binop :
|PLUS {Add}
|MINUS {Sub}
|STAR {Mul}
|DIV {Div}
|LT {Lt}
|LE {Le}
|LG {Lg}
|REM {Rem}
;
expression:
| n=INT { Int(n) }
| TRUE {Bool (true)}
| FALSE {Bool (false)}
| e1=expression  binop e2=expression {Binop(binop, e1, e2)}
| MINUS e = expression {Unop(Opp,e)} %prec U_MINUS
;
