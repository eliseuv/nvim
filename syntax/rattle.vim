" Rattle: Rust's syntax, with AnTT in the braces of its clauses and ghost items.
" Rust's tree-sitter parser isn't used, since it fails on much of a file with contracts.
if exists("b:current_syntax")
  finish
endif

runtime! syntax/rust.vim
unlet! b:current_syntax
syn include @rattleAntt syntax/antt.vim
unlet! b:current_syntax

" These are words only before a clause: `requires { .. }`, `ensures* { .. }`, `always io { .. }`,
" `ensures NAME { .. }`, `ghost NAME: { .. }` and `ghost NAME = { .. }`.
syn match rattleClause /\<\%(always\|canceled\|ensures\|ghost\|panics_only_if\|requires\|spec\|total_if\)\>\*\?\ze\%(\_s\+\h\w*\)\?\_s*[:=]\?\_s*{/ nextgroup=rattleClauseName,rattleClauseText skipwhite skipempty
syn match rattleClauseName /\h\w*/ contained nextgroup=rattleClauseSign,rattleClauseText skipwhite skipempty
syn match rattleClauseSign /[:=]/ contained nextgroup=rattleClauseText skipwhite skipempty
syn region rattleClauseText matchgroup=rattleClauseBrace start=/{/ end=/}/ contained contains=@rattleAntt

hi def link rattleClause Keyword
hi def link rattleClauseName Identifier
hi def link rattleClauseSign Operator
hi def link rattleClauseBrace Delimiter

" A long clause has to be in view of the search for where to start.
syn sync minlines=300

let b:current_syntax = "rattle"
