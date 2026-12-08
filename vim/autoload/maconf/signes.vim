" ==============================================================
"  autoload/maconf/signes.vim : signes git dans la marge (lignes
"  ajoutées, modifiées, supprimées par rapport au dernier commit).
"  Réglages et raccourcis : conf/signes.vim
" ==============================================================

let s:groupe = 'maconf_git'

function! s:Definir() abort
  if exists('s:definis')
    return
  endif
  call sign_define('MaconfGitAjout', {'text': '▎', 'texthl': 'SignAjout'})
  call sign_define('MaconfGitModif', {'text': '▎', 'texthl': 'SignModif'})
  call sign_define('MaconfGitSuppr', {'text': '▁', 'texthl': 'SignSuppr'})
  call sign_define('MaconfGitSupprHaut', {'text': '▔', 'texthl': 'SignSuppr'})
  let s:definis = 1
endfunction

" --------------------------------------------------------------
" 1. Calcul (sans git : testable seul)
" --------------------------------------------------------------
" Blocs de différences entre deux listes de lignes, au format de
" « @@ -a,b +c,d @@ » : [a, b, c, d]. Quand d vaut 0 (lignes
" supprimées), c est la ligne après laquelle elles étaient (0 = au début).
function! maconf#signes#hunks(ancien, nouveau) abort
  if exists('*diff')
    let res = []
    for h in diff(a:ancien, a:nouveau, {'output': 'indices'})
      call add(res, [h.from_idx + (h.from_count ? 1 : 0), h.from_count,
            \ h.to_idx + (h.to_count ? 1 : 0), h.to_count])
    endfor
    return res
  endif
  return s:HunksExterne(a:ancien, a:nouveau)
endfunction

" Vim sans diff() (avant 9.1.0071) : la commande diff du système
function! s:HunksExterne(ancien, nouveau) abort
  if !executable('diff')
    return []
  endif
  let [fa, fb] = [tempname(), tempname()]
  call writefile(a:ancien, fa)
  call writefile(a:nouveau, fb)
  let sortie = systemlist('diff -U0 ' . shellescape(fa) . ' ' . shellescape(fb))
  call delete(fa)
  call delete(fb)
  let res = []
  for l in sortie
    let m = matchlist(l, '^@@ -\(\d\+\)\%(,\(\d\+\)\)\= +\(\d\+\)\%(,\(\d\+\)\)\= @@')
    if !empty(m)
      call add(res, [str2nr(m[1]), m[2] ==# '' ? 1 : str2nr(m[2]),
            \ str2nr(m[3]), m[4] ==# '' ? 1 : str2nr(m[4])])
    endif
  endfor
  return res
endfunction

" Blocs -> [[ligne, type]], type : Ajout, Modif, Suppr (lignes
" supprimées juste en dessous) ou SupprHaut (au début du fichier)
function! maconf#signes#depuis_hunks(hunks) abort
  let signes = {}
  for [a, b, c, d] in a:hunks
    if b == 0
      for l in range(c, c + d - 1)
        let signes[l] = 'Ajout'
      endfor
    elseif d == 0
      let [l, type] = c == 0 ? [1, 'SupprHaut'] : [c, 'Suppr']
      if !has_key(signes, l)
        let signes[l] = type
      endif
    else
      for l in range(c, c + d - 1)
        let signes[l] = l - c < b ? 'Modif' : 'Ajout'
      endfor
    endif
  endfor
  return map(sort(keys(signes), 'N'), '[str2nr(v:val), signes[v:val]]')
endfunction

" --------------------------------------------------------------
" 2. Version du dernier commit et placement des signes
" --------------------------------------------------------------
" Lignes du fichier dans HEAD, ou v:null (hors dépôt, fichier non suivi,
" fichier trop gros, git absent)
function! s:Base(buf) abort
  let f = fnamemodify(bufname(a:buf), ':p')
  if !executable('git') || !filereadable(f) || getfsize(f) > 1000000
    return v:null
  endif
  let lignes = systemlist('git -C ' . shellescape(fnamemodify(f, ':h'))
        \ . ' show ' . shellescape('HEAD:./' . fnamemodify(f, ':t')) . ' 2>/dev/null')
  return v:shell_error ? v:null : lignes
endfunction

" Recalcule les signes du buffer ; rafraichir : relire la version de HEAD
" (à l'ouverture, à l'enregistrement, après une commande externe)
function! maconf#signes#maj(buf, rafraichir) abort
  if !bufexists(a:buf)
    return
  endif
  call s:Definir()
  call sign_unplace(s:groupe, {'buffer': a:buf})
  call setbufvar(a:buf, 'maconf_git_debuts', [])
  if !get(g:, 'maconf_signes_git', 1) || getbufvar(a:buf, '&buftype') !=# ''
    return
  endif
  if a:rafraichir || type(getbufvar(a:buf, 'maconf_git_base', 0)) == v:t_number
    call setbufvar(a:buf, 'maconf_git_base', s:Base(a:buf))
  endif
  let base = getbufvar(a:buf, 'maconf_git_base')
  if type(base) != v:t_list
    return
  endif
  let hunks = maconf#signes#hunks(base, getbufline(a:buf, 1, '$'))
  call sign_placelist(map(maconf#signes#depuis_hunks(hunks), {_, s ->
        \ {'buffer': a:buf, 'group': s:groupe, 'lnum': s[0],
        \  'name': 'MaconfGit' . s[1], 'priority': 5}}))
  call setbufvar(a:buf, 'maconf_git_debuts',
        \ uniq(map(hunks, 'max([1, v:val[2]])')))
endfunction

" ]h / [h : changement suivant / précédent
function! maconf#signes#suivant(sens) abort
  let debuts = get(b:, 'maconf_git_debuts', [])
  let l = line('.')
  let cibles = a:sens > 0 ? filter(copy(debuts), 'v:val > l')
        \ : reverse(filter(copy(debuts), 'v:val < l'))
  if empty(cibles)
    call maconf#avertir(empty(debuts) ? 'Aucun changement depuis le dernier commit'
          \ : 'Pas d''autre changement ' . (a:sens > 0 ? 'plus bas' : 'plus haut'))
    return
  endif
  normal! m'
  call cursor(cibles[0], 1)
endfunction

" Espace+ug : afficher / cacher les signes dans tous les buffers
function! maconf#signes#basculer() abort
  let g:maconf_signes_git = !get(g:, 'maconf_signes_git', 1)
  for info in getbufinfo({'bufloaded': 1})
    call maconf#signes#maj(info.bufnr, 0)
  endfor
  echo 'Signes git : ' . (g:maconf_signes_git ? 'affichés' : 'cachés')
endfunction
