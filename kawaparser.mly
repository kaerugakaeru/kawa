%{

  open Lexing
  open Kawa

%}

%token <int> INT
%token TRUE FALSE
%token PLUS MINUS U_MINUS STAR DIV LE LT GT GE REM(*Reste division*) ASSIGN EQ(*egalite*) NEQ AND OR NOT
%token <string> IDENT
%token MAIN
%token LPAR RPAR DOT COMMA BEGIN END SEMI
%token PRINT IF ELSE WHILE RETURN EXPR THIS NEW NEWC
%token EOF

%left LT LE GT GE REM EQ NEQ AND OR NOT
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
| x=IDENT ASSIGN e=expression SEMI {Set(Var x, e)}
| IF LPAR e=expression RPAR BEGIN s1=list(instruction) END ELSE BEGIN s2=list(instruction) END {If(e, s1, s2)}
| WHILE LPAR e=expression RPAR BEGIN  s1 = list(instruction) END {While(e,s1)}
| RETURN e=expression SEMI {Return(e)}
| EXPR e=expression {Expr(e)}
;
%inline binop :
|PLUS {Add}
|MINUS {Sub}
|STAR {Mul}
|DIV {Div}
|LT {Lt}
|LE {Le}
|GT {Gt}
|GE {Ge}
|EQ {Eq}
|NEQ {Neq}
|AND {And}
|OR {Or}
|REM {Rem}
;
expression:
| n=INT { Int(n) }
| TRUE {Bool (true)}
| FALSE {Bool (false)}
| THIS {This}
| x = IDENT {Get(Var x)}
| e=expression DOT i=IDENT { Get(Field(e,i))}
| e1=expression op=binop e2=expression {Binop(op, e1, e2)}
| MINUS e = expression {Unop(Opp,e)} %prec U_MINUS
| NOT e = expression {Unop(Not, e)} 
| NEW e = IDENT {New(e)}
| NEWC e = IDENT args = separated_list(COMMA,expression) {NewCstr(e,args)}
| e=expression DOT i=IDENT RPAR s1=separated_list(COMMA,expression) LPAR {MethCall(e,i,s1)}
;
