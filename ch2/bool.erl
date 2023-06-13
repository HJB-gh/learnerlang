-module(bool).
-export([b_not/1, b_and/2, b_nand/2]).
%you could build a computer out of this.
%textbook says no logical constructs, pure pattern matching.

b_not(true) -> false;
b_not(false) -> true.

b_and(true,true) -> true;
b_and(_Y,_X) -> false.

b_nand(Y,X) -> 
  b_not(b_and(Y,X)).
