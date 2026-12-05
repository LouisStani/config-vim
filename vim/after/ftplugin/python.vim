" ==============================================================
"  after/ftplugin/python.vim : réglages et commandes pour le Python
"  Analyse : flake8 et mypy uniquement, puis suppression des caches.
"  Tout est local au buffer.
" ==============================================================
if exists('b:did_maconf_ftplugin')
  finish
endif
let b:did_maconf_ftplugin = 1

" --------------------------------------------------------------
" 1. Options
" --------------------------------------------------------------
setlocal expandtab tabstop=4 shiftwidth=4 softtabstop=4
setlocal colorcolumn=80 foldmethod=indent foldnestmax=3
setlocal commentstring=#\ %s

" --------------------------------------------------------------
" 2. Outils
" --------------------------------------------------------------
" Racine du projet : le dossier qui contient .git, sinon celui du fichier
function! s:Racine() abort
  return maconf#racine(['.git'])
endfunction

" Supprime .mypy_cache et les dossiers __pycache__ sous la racine du
" projet, et rien d'autre
function! s:Nettoyer() abort
  let racine = s:Racine()
  let caches = glob(racine . '/**/__pycache__', 1, 1)
        \ + glob(racine . '/**/.mypy_cache', 1, 1)
        \ + glob(racine . '/.mypy_cache', 1, 1)
  let n = 0
  for d in uniq(sort(caches))
    let d = fnamemodify(d, ':p:h')
    " jamais dans un environnement virtuel ni dans node_modules
    if isdirectory(d) && index(['__pycache__', '.mypy_cache'], fnamemodify(d, ':t')) >= 0
          \ && stridx(d, racine . '/') == 0
          \ && d[len(racine):] !~# '/\%(\.\=venv\|env\|node_modules\|site-packages\)/'
      call delete(d, 'rf')
      let n += 1
    endif
  endfor
  return n
endfunction

let s:efm = '%f:%l:%c: %m,%f:%l: %m,%-G%.%#'

" Erreur de compilation Python : « File "x.py", line 3 » … « SyntaxError: … »
function! s:AnalyseCompile(lignes, dir) abort
  let fichier = ''
  let ligne = 0
  for l in a:lignes
    let m = matchlist(l, 'File "\(.\{-}\)", line \(\d\+\)')
    if !empty(m)
      let [fichier, ligne] = [m[1], str2nr(m[2])]
    endif
  endfor
  let message = get(filter(copy(a:lignes), 'v:val =~# ''^\h\w*\(Error\|Warning\)'''), -1, '')
  if empty(fichier) || empty(message)
    return []
  endif
  return [{'filename': fichier, 'lnum': ligne, 'text': '[python] ' . message, 'valid': 1}]
endfunction

" pytest s'il est importable, sinon unittest (calculé une fois)
function! s:Pytest() abort
  if !exists('g:maconf_pytest')
    call system('python3 -c "import pytest" 2>/dev/null')
    let g:maconf_pytest = !v:shell_error
  endif
  return g:maconf_pytest
endfunction

" --------------------------------------------------------------
" 3. Commandes uniformes
" --------------------------------------------------------------
" :Lint : flake8 puis mypy sur le fichier, puis nettoyage des caches
function! s:Lint() abort
  let f = shellescape(expand('%:p'))
  let dir = s:Racine()
  call maconf#etapes('Lint Python', [
        \ {'outil': 'flake8', 'requis': 'flake8', 'cmd': 'flake8 ' . f,
        \  'dir': dir, 'efm': s:efm},
        \ {'outil': 'mypy', 'requis': 'mypy',
        \  'cmd': 'mypy --show-column-numbers --no-error-summary --no-color-output '
        \       . '--hide-error-context ' . f,
        \  'dir': dir, 'efm': s:efm},
        \ ], function('s:NettoyerMessage'))
endfunction

function! s:NettoyerMessage() abort
  let n = s:Nettoyer()
  return n ? n . ' cache(s) supprimé(s)' : ''
endfunction

" :Build : vérifie que le fichier compile (sans écrire de .pyc)
function! s:Build() abort
  let script = 'import sys; compile(open(sys.argv[1], "rb").read(), sys.argv[1], "exec")'
  call maconf#etapes('Build Python', [{'outil': 'python', 'requis': 'python3',
        \ 'cmd': 'python3 -B -c ' . shellescape(script) . ' ' . shellescape(expand('%:p')),
        \ 'dir': s:Racine(), 'analyse': function('s:AnalyseCompile')}])
endfunction

function! s:Run(args) abort
  silent! update
  execute '!python3 ' . shellescape(expand('%:p'), 1) . (empty(a:args) ? '' : ' ' . a:args)
  call s:Nettoyer()
endfunction

" :Test : tous les tests du projet ; :TestPkg : seulement ce fichier.
" -B et -p no:cacheprovider : ni .pyc ni .pytest_cache
function! s:Test(portee) abort
  silent! update
  let cible = a:portee ==# 'fichier' ? ' ' . shellescape(expand('%:p')) : ''
  if s:Pytest()
    let cmd = 'python3 -B -m pytest -p no:cacheprovider' . cible
  else
    let cmd = a:portee ==# 'fichier'
          \ ? 'python3 -B -m unittest' . cible
          \ : 'python3 -B -m unittest discover'
  endif
  call maconf#terminal('bas', s:Racine(), cmd)
endfunction

command! -buffer Lint    call s:Lint()
command! -buffer Format  call maconf#formater('', 'Pas de formateur Python : seulement flake8 et mypy (:Lint)')
command! -buffer -nargs=* Run call s:Run(<q-args>)
command! -buffer Build   call s:Build()
command! -buffer Test    call s:Test('projet')
command! -buffer TestPkg call s:Test('fichier')

" --------------------------------------------------------------
" 4. Paramètres cohérents
" --------------------------------------------------------------
" "self, a, b=1, *args, c: int = 2, **kw" -> [a, b, args, c, kw]
function! s:Noms(liste) abort
  let noms = map(maconf#morceaux(a:liste), 'matchstr(v:val, ''^\*\{0,2}\zs\h\w*'')')
  return filter(noms, 'v:val !~# ''^\%(self\|cls\)\=$''')
endfunction

" Corps : toutes les lignes plus indentées que le def
function! s:Fonctions() abort
  let res = []
  let fin = line('$')
  for l in range(1, fin)
    let texte = getline(l)
    if texte !~# '^\s*\%(async\s\+\)\=def\s\+\h\w*\s*('
      continue
    endif
    let indent = indent(l)
    let s = l
    let sig = texte
    while s < fin && maconf#parenthese(sig, match(sig, '('))[1] < 0
      let s += 1
      let sig .= ' ' . getline(s)
    endwhile
    let e = s
    while e < fin && (getline(e + 1) =~# '^\s*$' || indent(e + 1) > indent)
      let e += 1
    endwhile
    call add(res, [l, s, e, s:Noms(maconf#parenthese(sig, match(sig, '('))[0])])
  endfor
  return res
endfunction

" ni argument nommé d'un appel : f(p=1) (sauf dans la signature)
function! s:Exclure(texte, deb, fin, signature) abort
  return !a:signature && a:texte[a:fin :] =~# '^=[^=]'
endfunction

let b:maconf_parametres = [function('s:Fonctions'), function('s:Exclure')]

" --------------------------------------------------------------
" 5. Annulation (si le type de fichier change)
" --------------------------------------------------------------
let b:undo_ftplugin = (empty(get(b:, 'undo_ftplugin', '')) ? '' : b:undo_ftplugin . ' | ')
      \ . 'setlocal expandtab< tabstop< shiftwidth< softtabstop< colorcolumn<'
      \ . ' foldmethod< foldnestmax< commentstring<'
      \ . ' | ' . join(map(['Lint', 'Format', 'Run', 'Build', 'Test', 'TestPkg'],
      \   '"silent! delcommand -buffer " . v:val'), ' | ')
      \ . ' | unlet! b:did_maconf_ftplugin b:maconf_parametres'
