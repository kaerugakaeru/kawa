%{

  open Lexing
  open Kawa

%}

%token <int> INT
%token TRUE FALSE
%token PLUS MINUS U_MINUS STAR DIV LE LT
%token <string> IDENT
%token MAIN
%token LPAR RPAR BEGIN END SEMI
%token PRINT
%token EOF

%left LT LE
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
;

expression:
| n=INT { Int(n) }
| TRUE {Bool (true)}
| FALSE {Bool (false)}
| e1=expression  PLUS e2=expression {Binop(Add, e1, e2)}
| e1=expression  MINUS e2=expression {Binop(Sub, e1, e2)}
| e1=expression  STAR e2=expression {Binop(Mul, e1, e2)}
| e1=expression  DIV e2=expression {Binop(Div, e1, e2)}
| MINUS e = expression {Unop(Opp,e)} %prec U_MINUS
|e1=expression  LT e2=expression {Binop(Lt, e1, e2)}
|e1=expression  LE e2=expression {Binop(Le, e1, e2)}
;
