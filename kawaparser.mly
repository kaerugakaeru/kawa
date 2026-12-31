%{

  open Lexing
  open Kawa

%}

%token <int> INT
%token TRUE FALSE
%token PLUS MINUS STAR DIV REM 
%token LE LT EQ NEQ GT GE 
%token ASSIGN AND OR NOT
%token VAR TINT TBOOL TVOID
%token <string> IDENT
%token MAIN
%token LPAR RPAR BEGIN END SEMI 
%token DOT COMMA
%token PRINT IF ELSE WHILE RETURN (*EXPR*) NEW
%token THIS
%token EOF

%left OR
%left AND
%left EQ NEQ 
%left LE LT GE GT 
%left PLUS MINUS
%left STAR DIV REM
%nonassoc UNAIRE
%left DOT

%start program
%type <Kawa.program> program

%%

program:
| (*Liste de variables globales*) globals = list (var_decl) MAIN BEGIN main=list(instruction) END EOF
    { {classes=[]; globals; main} }
;

var_decl:
|VAR t=typ x=IDENT SEMI {(x,t)}
;

typ:
|TINT {TInt}
|TBOOL {TBool}
|c=IDENT {TClass c}
|TVOID {TVoid}
;

instruction:
(*affichage*)
| PRINT LPAR e=expression RPAR SEMI { Print(e) }

(*set*)
| x=IDENT ASSIGN e=expression SEMI { Set(Var x, e) }

(*if / while*)
| IF LPAR e=expression RPAR BEGIN s1=list(instruction) END ELSE BEGIN s2=list(instruction) END { If(e, s1, s2) }
(*Le IF me parrait bizzare avec le EQ, on peut laisser juste l'expression sans le EQ*)
| WHILE LPAR e=expression RPAR BEGIN s1=list(instruction) END {While(e, s1)}

(*fin fonction*)
| RETURN e=expression SEMI { Return(e) }

%inline binop:
| PLUS { Add }
| MINUS { Sub }
| STAR { Mul }
| DIV { Div }

| EQ { Eq }
| LT { Lt }
| LE { Le }
| NEQ { Neq }
| GT { Gt }
| GE { Ge }
| REM { Rem }

| AND { And }
| OR { Or }

expression:
(*n*)
| n=INT { Int(n) } 

(*booleens*)
| TRUE { Bool(true) }
| FALSE { Bool(false) }

(*memoire access*)
| x=IDENT { Get(Var x) }
| e=expression DOT i=IDENT { Get(Field(e, i)) }

(*this*)
| THIS { This }

(*binop*)
| e1=expression op=binop e2=expression { Binop(op, e1, e2 ) }

(*unop*)
| MINUS e1=expression %prec UNAIRE { Unop(Opp, e1) }
| NOT e1=expression %prec UNAIRE { Unop(Not, e1) }

(*parentheses*)
| LPAR e=expression RPAR { e }

(*creation nouvelle obj*)
| NEW e=IDENT { New(e)}
| NEW i=IDENT LPAR args=separated_list(COMMA, expression) RPAR { NewCstr(i, args) }

(*appel methode*)
|e=expression DOT i=IDENT LPAR args=separated_list(COMMA, expression) RPAR { MethCall(e, i, args) }
;


