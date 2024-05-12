%Exercise 3-8: Evaluating and compiling expressions.
%need four main bits, lexer, parser, transformer/generator, stack machine
-module(ece).
-export([parse/1, eval/1, pretty_print/1, comp/1, sim/1, simp/1]).
-import(io_lib, [char_list/1]).
-import(re, [run/2]).

%parsing normally just means syntax analysis
%char_list is good enough for this code
parse(Exp) -> parse(lex(Exp, 0), {root}).

%I need to understand recursive descent parsing before I can do this right

%where the fuck did I get to with this? 
%how do I enforce PE(DM)(AS)?  - Pratt Parsing.
%https://journal.stuffwithstuff.com/2011/03/19/pratt-parsers-expression-parsing-made-easy/
%is erlange:append_element even a good idea? Is a good way to use
%tuples?
%I need to think about how I'm going to parse this.
%Some things to consider:
% Parenthetical groupings.
% PEDMAS - worry about this later, get a basic parser working.
% Negative unary operators.
% valid token sequences.
% unexpected tokens?
% maybe have a unique function for each type of token? Is that stupid?
%{operator, operand1, operand2} where operands 1 and 2 could be subexpressions.
%The only exception to this is going to be the unary negative operator.
%what do I do about invalid numbers? like 3.4.5?
%check for unknown tokens first?
parse([H | T], AST) ->
  %proceed in two 'phases'. This isn't efficient but it makes parsing easier
  %to think about
  %phase 1: check for unknown tokens, generate number nodes from separator and
  %numstr tokens. This could be viewed as a second round of lexing.
  %phase 2: actually run a parser over the token 'stream'
  U = check_unknown([H | T]),
  case U of
    true -> {error, unknown_tokens};
    false -> pratt([H | T], AST)
  end
  .

pratt([H | T], AST) -> AST.

 
%helper function for parsing numbers, takes token list from lex
%returns num node and remaining Tail
%Erlang string ops lol. I haven't even tested it and I already want to re-write
%this ugly function. Probably split separator handling and numeral string
%handling into to guarded clauses.
parse_num(N) -> parse_num(N, []).
parse_num([H | T], NumTokens) when element(1, H) == separator;
                                 element(1, H) == numstr ->
  parse_num(T, [NumTokens | [H]]); %potentially horribly inefficient
parse_num(T, NumTokens) -> %unguarded, could cause issue?
  %need to do type conversion here, then return {numNode, T} or a syntax error
  NumStr = unicode:characters_to_list(NumTokens), 
  %I've checked on the command line, string:to_float is probably not appropriate
  %given the way it handles strings like "7.7.7" or ".7"
  NumFloat = string:to_float(NumStr),
  {{num, NumFloat}, T}.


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
    $~ -> [{op, unary_minus} | lex(T, Acc)];%indicate a negative term
    $* -> [{op, multi} | lex(T, Acc)];
    $/ -> [{op, divide} | lex(T, Acc)];
    $. -> [{separator, decimal} | lex(T, Acc)];
    $  -> lex(T, Acc);%skip whitespace, idk if that's actually how it works
%This might be a stupid way to do things
    _  -> Taken = string:take([H | T], lists:seq($0, $9)),
         case element(1,Taken) of
           "" -> [{unknown, H} | lex(T, Acc)];
           Nn -> [{numstr, Nn} | lex(element(2,Taken), Acc)]
         end 
  end.

eval(Exp) -> Exp.

pretty_print(Exp) -> Exp.

comp(Exp) -> Exp.

sim(Code) -> Code.

simp(Code) -> Code.

%precedence 'table' helper function
p(T) when element(1,T) == paren ->  6; %Parentheses
%exponention not implemented            E
p(T) when element(2,T) == divide -> 5; %Division
p(T) when element(2,T) == multi ->  4; %Multiplication
p(T) when element(2,T) == add ->    3; %Addition
p(T) when element(2,T) == sub ->    2; %Subtraction
                                       %PEDMAS!
%operands - no precedence
p(T) when element(1,T) == num -> 0;
p(T) when element(1,T) == separator -> 0;
p(T) when element(2,T) == unary_minus -> 0. %not in pedmas, make it work.

%helper function for logging unknown tokens
check_unknown([H | T]) when element(1, H) == unknown ->
  io:fwrite("Error, unknown token: ~c~n", [element(2,H)]),
  check_unknown(T),
  %write it here. In a real world lexer it would be more sensible to collect all the
  %unknown tokens first, then print them with metadata. But this isn't a real world
  %lexer.
  true;
check_unknown([_H | T]) -> check_unknown(T); %unguarded func might cause issues
check_unknown([]) -> false.
