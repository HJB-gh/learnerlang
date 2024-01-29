%Exercise 3-8: Evaluating and compiling expressions.
%need four main bits, lexer, parser, transformer/generator, stack machine
-module(ece).
-export([parse/1, eval/1, pretty_print/1, c/1, sim/1, simp/1]).
-import(io_lib, [char_list/1]). %for char_list

%parsing normally just means syntax analysis
%char_list is good enough for this code
parse(Exp) ->
  case io_lib:char_list(Exp) of
    true -> parse(lex(Exp, 0)); %lex it first
    false -> io:write(Exp) %at this point Exp should just be a list of tokens
  end.

%I should be lexing the string first, it'll make syntax checking easier.
%this list can then be used to generate a kind of AST
%module - specifically try looking at strings, lists and arrays at https://erlang.org
%technically I should be doing paren matching in the syntax analysis.
lex([], 0) -> [{ok, no_unmatched_parens}];
lex([], Acc) when is_integer(Acc), Acc /= 0 -> 
  [{error, unmatched_parens}];
lex([_H | _T], Acc) when is_integer(Acc), Acc < 0 ->
  [{error, unmatched_parens}];
lex([H | T], Acc) -> 
  if
%begin building the token list here.
    H == $( -> [{paren, open} | lex(T, Acc+1)]; %effectively push
    H == $) -> [{paren, close} | lex(T, Acc-1)];
%remaining character types need to go here
    H == $+ -> [{op, add} | lex(T, Acc)];
    H == $- -> [{op, sub} | lex(T, Acc)];
    H == $~ -> [{op, unary_minus} | lex(T, Acc)];
    H == $* -> [{op, multi} | lex(T, Acc)];
    H == $/ -> [{op, divide} | lex(T, Acc)];
    H == $. -> [{ooak, decimal} | lex(T, Acc)];%the decimal is a one-of-a-kind symbol here
%need a numeral lexer? - nope try the re: module (for regex)
%also need to handle whitespace properly
%maybe add modulo and exponentiation?
%how do I do numbers? Specific helper func? - I reckon so?
%true -> will become the 'unrecognized' character statement
    true -> [{some, thing} | lex(T, Acc)] %Skip non-paren character
  end.

eval(Exp) -> Exp.

pretty_print(Exp) -> Exp.

c(Exp) -> Exp.

sim(Code) -> Code.

simp(Code) -> Code.
