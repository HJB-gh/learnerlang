%Exercise 3-8: Evaluating and compiling expressions.
%need four main bits, lexer, parser, transformer/generator, stack machine
-module(ece).
-export([parse/1, eval/1, pretty_print/1, c/1, sim/1, simp/1]).

%parse helper parses the tokenized string of the lex helper.
parse(Exp) -> parse_helper(lex_helper(Exp, 0)).

%I should be lexing the string first, it'll make syntax checking easier.
%this lex_helper can then be used to generate a kind of AST
%There might be a splitter or tokenizer function available in a standard library
%module - specifically try looking at strings, lists and arrays at https://erlang.org
lex_helper([], 0) -> {ok, no_unmatched_parens};
lex_helper([], Acc) when is_integer(Acc), Acc /= 0 -> 
  {error, unmatched_parens};
lex_helper([_H | _T], Acc) when is_integer(Acc), Acc < 0 ->
  {error, unmatched_parens};
lex_helper([H | T], Acc) -> 
  if
%begin building the token list here.
    H == $( -> [{paren, open} | lex_helper(T, Acc+1)]; %effectively push
    H == $) -> [{paren, close} | lex_helper(T, Acc-1)];
%remaining character types need to go here
    H == $+ -> [{op, add} | lex_helper(T, Acc)];
    H == $- -> [{op, sub} | lex_helper(T, Acc)];
    H == $~ -> [{op, unary_minus} | lex_helper(T, Acc)];
    H == $* -> [{op, multi} | lex_helper(T, Acc)];
    H == $/ -> [{op, divide} | lex_helper(T, Acc)];
%maybe add modulo and exponentiation?
%how do I do numbers? Specific helper func? - I reckon so?
%true -> will become the 'unrecognized' character statement
    true -> io:fwrite("no paren~n"), lex_helper(T, Acc) %Skip non-paren character
  end.

eval(Exp) -> Exp.

pretty_print(Exp) -> Exp.

c(Exp) -> Exp.

sim(Code) -> Code.

simp(Code) -> Code.
