" ==============================================================
"  after/ftplugin/make.vim : réglages et commandes pour les Makefile
"  Tout est local au buffer.
" ==============================================================
if exists('b:did_maconf_ftplugin')
  finish
endif
let b:did_maconf_ftplugin = 1

" --------------------------------------------------------------
" 1. Options : de vraies tabulations, jamais converties en espaces
" --------------------------------------------------------------
setlocal noexpandtab tabstop=8 shiftwidth=8 softtabstop=0
setlocal commentstring=#\ %s

" --------------------------------------------------------------
" 2. Commandes uniformes
" --------------------------------------------------------------
let s:efm = '%f:%l: %m,%-G%.%#'

" :Lint : make -n (simulation) détecte les erreurs de syntaxe sans rien lancer
function! s:Lint() abort
  call maconf#etapes('Lint Makefile', [{'outil': 'make -n', 'requis': 'make',
        \ 'cmd': '(make -n -f ' . shellescape(expand('%:t')) . ' 2>&1 >/dev/null)',
        \ 'dir': expand('%:p:h'), 'efm': s:efm}])
endfunction

function! s:Build() abort
  call maconf#etapes('Build', [{'outil': 'make', 'requis': 'make',
        \ 'cmd': 'make -f ' . shellescape(expand('%:t')), 'dir': expand('%:p:h'),
        \ 'efm': '%-GIn file included%.%#,%f:%l:%c: %m,%f:%l: %m,%-G%.%#'}])
endfunction

function! s:Run(args) abort
  silent! update
  execute '!make -C ' . shellescape(expand('%:p:h'), 1) . (empty(a:args) ? '' : ' ' . a:args)
endfunction

function! s:Test() abort
  silent! update
  call maconf#terminal('bas', expand('%:p:h'), 'make test')
endfunction

command! -buffer Lint   call s:Lint()
command! -buffer Format call maconf#formater('', 'Pas de formateur pour les Makefile')
command! -buffer -nargs=* Run call s:Run(<q-args>)
command! -buffer Build  call s:Build()
command! -buffer Test   call s:Test()

" --------------------------------------------------------------
" 3. Annulation (si le type de fichier change)
" --------------------------------------------------------------
let b:undo_ftplugin = (empty(get(b:, 'undo_ftplugin', '')) ? '' : b:undo_ftplugin . ' | ')
      \ . 'setlocal expandtab< tabstop< shiftwidth< softtabstop< commentstring<'
      \ . ' | ' . join(map(['Lint', 'Format', 'Run', 'Build', 'Test'],
      \   '"silent! delcommand -buffer " . v:val'), ' | ')
      \ . ' | unlet! b:did_maconf_ftplugin'
