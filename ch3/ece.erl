%Exercise 3-8: Evaluating and compiling expressions.
%need four main bits, lexer, parser, transformer/generator, stack machine
-module(ece).
-export([parse/1, eval/1, pretty_print/1, c/1, sim/1, simp/1]).
-import(io_lib, [char_list/1]). %for char_list
-import(re, [run/2]).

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
  case H of 
%begin building the token list here.
    $( -> [{paren, open} | lex(T, Acc+1)]; %effectively push
    $) -> [{paren, close} | lex(T, Acc-1)];
    %remaining character types need to go here
    $+ -> [{op, add} | lex(T, Acc)];
    $- -> [{op, sub} | lex(T, Acc)];
    $~ -> [{op, unary_minus} | lex(T, Acc)];
    $* -> [{op, multi} | lex(T, Acc)];
    $/ -> [{op, divide} | lex(T, Acc)];
    $. -> [{separator, decimal} | lex(T, Acc)];
    $  -> lex(T, Acc);%skip whitespace
%This might be a stupid way to do things
    _  -> Taken = string:take([H | T], lists:seq($0, $9)),
         case element(1,Taken) of
           "" -> [{unknown, H} | lex(T, Acc)];
           Nn -> [{numstr, Nn} | lex(element(2,Taken), Acc)]
         end 
  end.

eval(Exp) -> Exp.

pretty_print(Exp) -> Exp.

c(Exp) -> Exp.

sim(Code) -> Code.

simp(Code) -> Code.
