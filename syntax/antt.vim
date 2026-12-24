" AnTT. Tree-sitter colors .antt files, so this is for the clauses in Rattle files
" (syntax/rattle.vim), and for a machine without the parser.
" The words are those of antt/tools/words/words.json.
if exists("b:current_syntax")
  finish
endif

" A name is any run of characters but these, so `a-b`, `a--b` and `x≡y` are each one name.
" Of the items that match at one place the last wins, so this comes first.
syn match anttName /[^[:space:]"(),.;@{}«»⦃⦄]\+/
syn match anttOperator /[^[:space:][:alnum:]"(),.;@{}«»⦃⦄_'ℕℤℚℝℓ]\+\ze\%([[:space:]"(),.;@{}«»⦃⦄]\|$\)/
syn match anttType /[A-Zℕℤℚℝ][^[:space:]"(),.;@{}«»⦃⦄]*/
syn match anttProjection /\.[^[:space:]"(),.;@{}«»⦃⦄A-Zℕℤℚℝ][^[:space:]"(),.;@{}«»⦃⦄]*/
syn match anttQuoted /«[^«»]*»/
syn match anttNumber /\d[0-9a-fA-Fxob_]*\ze\%([[:space:]"(),.;@{}«»⦃⦄]\|$\)/
syn match anttNumber /b'\%(\\x\x\x\|\\.\|[^'\\]\)'/
syn match anttKeyword /\%(data\|record\|where\|module\|mutual\|deriving\|use\|from\|mod\|pub\|package\|unfoldable\|abbrev\|axiom\|unfold\|open\|unfolding\|ruleset\|let\|in\|do\|elim\|as\|infix\|infixl\|infixr\|Type\|coe\|fcoe\|tcoe\|hcom\|com\|λ\)\ze\%([[:space:]"(),.;@{}«»⦃⦄]\|$\)/
syn match anttSign /\%(→\|×\|:\|=\|↦\||\|_\)\ze\%([[:space:]"(),.;@{}«»⦃⦄]\|$\)/
syn match anttHole /?[^[:space:]"(),.;@{}«»⦃⦄]*/
syn match anttComment /--.*/ contains=@Spell
syn region anttString start=/"/ skip=/\\./ end=/"/
" These nest, so that a clause of Rattle ends at its own brace.
syn region anttBraces matchgroup=anttDelimiter start=/{/ end=/}/ transparent
syn region anttHoleBraces matchgroup=anttHole start=/{!/ end=/!}/ transparent
syn region anttBlockComment start=/{-/ end=/-}/ contains=anttBlockComment,@Spell

hi def link anttOperator Operator
hi def link anttType Type
hi def link anttProjection @property
hi def link anttNumber Number
hi def link anttKeyword Keyword
hi def link anttSign Operator
hi def link anttHole Special
hi def link anttComment Comment
hi def link anttBlockComment Comment
hi def link anttString String
hi def link anttDelimiter Delimiter

let b:current_syntax = "antt"
