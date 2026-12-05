" ==============================================================
"  .vimrc : C / Python / Go / Makefile
"  Vim 9.1+ · aucun plugin · aucune installation requise
"  <leader> = Espace · Espace+H affiche les raccourcis
" ==============================================================

" --------------------------------------------------------------
" 1. Base
" --------------------------------------------------------------
set nocompatible
set encoding=utf-8
scriptencoding utf-8
set fileencoding=utf-8
set fileformats=unix,dos
set background=dark
filetype plugin indent on
syntax enable
silent! packadd! matchit          " % saute entre if/else, #if/#endif...

set belloff=all
set hidden                        " changer de buffer sans sauvegarder
set history=1000
set backspace=indent,eol,start
set autoread
set updatetime=250
set timeoutlen=500 ttimeoutlen=10 " pas de latence sur Echap
set nrformats-=octal
set mouse=a
if has('clipboard')
  set clipboard=unnamedplus
endif

set number
set cursorline
set signcolumn=yes
set scrolloff=8 sidescrolloff=8
set wrap linebreak breakindent
let &showbreak = '↪ '
set display=lastline
set splitright splitbelow
silent! set splitkeep=screen
set wildmenu wildmode=longest:full,full
silent! set wildoptions=pum
set completeopt=menuone,noselect
set complete-=i
set shortmess+=c

set ignorecase smartcase
set incsearch hlsearch

set autoindent
set expandtab tabstop=4 shiftwidth=4 softtabstop=4

set nobackup nowritebackup noswapfile
if has('persistent_undo')
  let s:undodir = $HOME . '/.vim/undodir'
  if !isdirectory(s:undodir)
    call mkdir(s:undodir, 'p', 0700)
  endif
  let &undodir = s:undodir
  set undofile
endif

set showcmd showmode laststatus=2
set foldlevelstart=99

" Caractères invisibles : tabulations en guides, espaces de fin en « · »
set list
let &listchars = 'tab:│ ,trail:·,nbsp:␣'
silent! let &listchars .= ',leadmultispace:│   '
set fillchars=vert:│,fold:─
silent! let &fillchars .= ',eob: '   " pas de « ~ » après la fin du fichier

" Couleurs vraies (aussi dans tmux) + curseur selon le mode
if has('termguicolors')
  if &term =~# 'tmux' || &term =~# 'screen'
    let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
    let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
  endif
  set termguicolors
endif
let &t_SI = "\e[6 q"   " insertion : barre
let &t_SR = "\e[4 q"   " remplacement : souligné
let &t_EI = "\e[2 q"   " normal : bloc

" Options des fichiers de syntaxe livrés avec Vim
let g:python_highlight_all = 1
let g:python_indent = {
      \ 'open_paren': 'shiftwidth()',
      \ 'nested_paren': 'shiftwidth()',
      \ 'continue': 'shiftwidth()',
      \ 'closed_paren_align_last_line': v:false,
      \ }
let g:c_syntax_for_h = 1        " les .h sont du C
let c_space_errors = 1          " espaces de fin de ligne en rouge (norminette)
let c_no_curly_error = 1

let g:go_highlight_functions = 1             " nom des fonctions déclarées
let g:go_highlight_function_calls = 1        " appels de fonction
let g:go_highlight_function_parameters = 1   " paramètres et récepteurs
let g:go_highlight_fields = 1                " champs : x.Champ
let g:go_highlight_types = 1                 " type Nom struct, Nom{...}
let g:go_highlight_operators = 1
let g:go_highlight_extra_types = 1           " bytes.Buffer, io.Reader...
let g:go_highlight_format_strings = 1        " %v, %d, %w dans les chaînes
let g:go_highlight_build_constraints = 1     " //go:build
let g:go_highlight_generate_tags = 1         " //go:generate
let g:go_highlight_variable_declarations = 1 " x := ...
let g:go_highlight_string_spellcheck = 0
let g:go_fmt_on_save = 1                     " Espace+uf pour basculer

" --------------------------------------------------------------
" 2. Couleurs
" --------------------------------------------------------------
" bg = 'NONE' pour garder le fond de ton terminal.
let s:c = {
      \ 'bg':      '#000000',
      \ 'bg1':     '#11111a',
      \ 'bg2':     '#1b1b29',
      \ 'sel':     '#2b3d73',
      \ 'fg':      '#e4e8f2',
      \ 'fg2':     '#b4bbd0',
      \ 'dim':     '#59607a',
      \ 'faint':   '#2c3046',
      \ 'comment': '#6e7b9a',
      \ 'op':      '#d0d6e4',
      \ 'violet':  '#c792ea',
      \ 'yellow':  '#ffd866',
      \ 'sky':     '#82d4ff',
      \ 'green':   '#5af78e',
      \ 'orange':  '#ffab70',
      \ 'pink':    '#ff7eb6',
      \ 'cyan':    '#56e0e0',
      \ 'red':     '#ff5f7a',
      \ 'blue':    '#6cb6ff',
      \ }

" Approximation 256 couleurs pour les terminaux sans couleurs vraies
let s:levels = [0, 95, 135, 175, 215, 255]
function! s:Near(v) abort
  let best = 0
  for i in range(1, 5)
    if abs(s:levels[i] - a:v) < abs(s:levels[best] - a:v)
      let best = i
    endif
  endfor
  return best
endfunction

function! s:Cterm(hex) abort
  if a:hex ==# 'NONE'
    return 'NONE'
  endif
  let r = str2nr(a:hex[1:2], 16)
  let g = str2nr(a:hex[3:4], 16)
  let b = str2nr(a:hex[5:6], 16)
  return string(16 + 36 * s:Near(r) + 6 * s:Near(g) + s:Near(b))
endfunction

" s:Hi(groupe, fg [, bg [, style]])
function! s:Hi(group, fg, ...) abort
  let bg = a:0 >= 1 ? a:1 : 'NONE'
  let style = a:0 >= 2 ? a:2 : 'NONE'
  let cstyle = substitute(style, 'undercurl', 'underline', 'g')
  execute 'highlight ' . a:group
        \ . ' guifg=' . a:fg . ' guibg=' . bg . ' gui=' . style
        \ . ' ctermfg=' . s:Cterm(a:fg) . ' ctermbg=' . s:Cterm(bg)
        \ . ' cterm=' . cstyle
endfunction

" Groupe sémantique -> groupes de syntaxe qui en héritent
let s:links = {
      \ 'XKeyword': [
      \   'Statement', 'Conditional', 'Repeat', 'Label', 'Keyword', 'Exception',
      \   'PreProc', 'Include', 'Define', 'Macro', 'PreCondit', 'StorageClass',
      \   'Structure', 'Typedef',
      \   'pythonStatement', 'pythonConditional', 'pythonRepeat', 'pythonOperator',
      \   'pythonException', 'pythonInclude', 'pythonAsync',
      \   'cOperator', 'cIncludeKw',
      \   'goPackage', 'goImport', 'goVar', 'goConst', 'goDeclaration',
      \   'goDeclType', 'goTypeDecl', 'goStatement', 'goConditional',
      \   'goLabel', 'goRepeat',
      \   'makeStatement', 'makeSpecTarget', 'makePreCondit', 'makeDefine',
      \ ],
      \ 'XFunction': [
      \   'Function',
      \   'pythonFunction', 'pythonFunctionCall', 'pythonDecorator',
      \   'pythonDecoratorName', 'pyCall',
      \   'cCustomFunc',
      \   'goFunction', 'goFunctionCall',
      \   'makeTarget', 'gitcommitSummary',
      \ ],
      \ 'XVariable': [
      \   'Identifier',
      \   'pyVariable', 'pythonAttr', 'cVariable',
      \   'goVarDefs', 'goVarAssign', 'goField',
      \   'makeIdent', 'netrwPlain',
      \ ],
      \ 'XClass': [
      \   'Type',
      \   'pythonExceptions', 'pythonExClass', 'pythonClass',
      \   'pyClassName', 'pyClassBase', 'pyClassUse', 'pyBuiltinType',
      \   'cUserType', 'cStructName',
      \   'goType', 'goSignedInts', 'goUnsignedInts', 'goFloats', 'goComplexes',
      \   'goExtraType', 'goTypeName', 'goTypeConstructor', 'goReceiverType',
      \   'gitcommitBranch',
      \ ],
      \ 'XString': [
      \   'String', 'Character',
      \   'pythonString', 'pythonRawString', 'pythonFString', 'pythonRawFString',
      \   'pythonBytes', 'pythonRawBytes', 'pythonQuotes', 'pythonTripleQuotes',
      \   'pythonDocstring', 'cIncluded', 'cIncludePath',
      \   'goString', 'goRawString', 'goImportString', 'goCharacter',
      \   'makeString',
      \ ],
      \ 'XLiteral': [
      \   'Number', 'Float', 'Boolean', 'Constant',
      \   'pythonNumber', 'pythonFloat', 'pythonHexNumber', 'pythonOctNumber',
      \   'pythonBinNumber', 'pythonBoolean', 'pythonNone', 'pyBool', 'pyConstant',
      \   'cMacroConst',
      \   'goPredefinedIdentifiers', 'goBoolean',
      \ ],
      \ 'XComment': [
      \   'Comment', 'SpecialComment',
      \   'pythonComment', 'pythonDoctest', 'pythonDoctestValue',
      \   'goComment', 'goBuildCommentStart',
      \   'gitcommitComment',
      \ ],
      \ 'XOperator': [
      \   'Operator', 'Delimiter', 'pyOperator', 'cOpSym',
      \   'goOperator', 'goPointerOperator', 'goVarArgs',
      \ ],
      \ 'XSelf': [
      \   'pySelf', 'pythonClassVar',
      \   'goReceiverVar', 'goParamName',
      \ ],
      \ 'XSpecial': [
      \   'Special', 'SpecialChar', 'Tag', 'Debug',
      \   'pythonEscape', 'pythonStrFormat', 'pythonStrFormatting',
      \   'pythonStrTemplate', 'pythonBuiltin', 'pythonBuiltinFunc',
      \   'pythonBuiltinObj', 'pyDunder', 'cFormat', 'cSpecial',
      \   'goSpecialString', 'goFormatSpecifier', 'goEscapeOctal', 'goEscapeC',
      \   'goEscapeX', 'goEscapeU', 'goEscapeBigU', 'goBuiltins',
      \   'goGenerate', 'goGenerateVariables', 'goBuildKeyword',
      \   'goBuildDirectives', 'goDirective',
      \ ],
      \ 'XNormal': ['makeCommands'],
      \ 'XDocLink': ['goDocLink'],
      \ 'XDocCode': ['goDocCode'],
      \ 'XAdd': ['diffAdded'],
      \ 'XDel': ['diffRemoved'],
      \ 'XChg': ['diffChanged'],
      \ 'XFile': ['diffFile', 'diffNewFile', 'diffOldFile'],
      \ 'XDir': ['netrwDir'],
      \ }

function! s:Highlights() abort
  let c = s:c

  " --- Palette sémantique ---
  call s:Hi('XKeyword',  c.violet)
  call s:Hi('XFunction', c.yellow)
  call s:Hi('XVariable', c.sky)
  call s:Hi('XClass',    c.green)
  call s:Hi('XString',   c.orange)
  call s:Hi('XLiteral',  c.pink)
  call s:Hi('XComment',  c.comment, 'NONE', 'italic')
  call s:Hi('XOperator', c.op)
  call s:Hi('XSelf',     c.blue, 'NONE', 'italic')
  call s:Hi('XSpecial',  c.cyan)
  call s:Hi('XNormal',   c.fg)
  call s:Hi('XDocLink',  c.sky,    'NONE', 'italic')
  call s:Hi('XDocCode',  c.fg2,    'NONE', 'italic')
  call s:Hi('XAdd',      c.green)
  call s:Hi('XDel',      c.red)
  call s:Hi('XChg',      c.yellow)
  call s:Hi('XFile',     c.violet, 'NONE', 'bold')
  call s:Hi('XDir',      c.sky,    'NONE', 'bold')

  for [target, names] in items(s:links)
    for name in names
      execute 'highlight! link ' . name . ' ' . target
    endfor
  endfor

  " --- Interface ---
  call s:Hi('Normal',       c.fg,      c.bg)
  call s:Hi('NonText',      c.dim)
  call s:Hi('EndOfBuffer',  c.bg,      c.bg)
  call s:Hi('SpecialKey',   c.faint)
  call s:Hi('Whitespace',   c.faint)
  call s:Hi('LineNr',       c.dim)
  call s:Hi('CursorLineNr', c.yellow,  c.bg1, 'bold')
  call s:Hi('CursorLine',   'NONE',    c.bg1)
  call s:Hi('CursorColumn', 'NONE',    c.bg1)
  call s:Hi('ColorColumn',  'NONE',    c.bg2)
  call s:Hi('SignColumn',   c.dim)
  call s:Hi('FoldColumn',   c.dim)
  call s:Hi('Folded',       c.comment, c.bg1, 'italic')
  call s:Hi('VertSplit',    c.faint,   c.bg)
  call s:Hi('WinSeparator', c.faint,   c.bg)
  call s:Hi('StatusLine',   c.fg2,     c.bg2)
  call s:Hi('StatusLineNC', c.dim,     c.bg1)
  call s:Hi('StatusLineTerm',   c.fg2, c.bg2)
  call s:Hi('StatusLineTermNC', c.dim, c.bg1)
  call s:Hi('StlMode',      c.bg,      c.violet, 'bold')
  call s:Hi('StlPos',       c.bg,      c.sky,    'bold')
  call s:Hi('StlWarn',      c.bg,      c.red,    'bold')
  call s:Hi('StlBranch',    c.green,   c.bg2,    'bold')
  call s:Hi('TabLine',      c.fg2,     c.bg2)
  call s:Hi('TabLineSel',   c.bg,      c.sky,    'bold')
  call s:Hi('TabLineFill',  c.dim,     c.bg1)
  call s:Hi('TabPage',      c.fg2,     c.faint)
  call s:Hi('TabPageSel',   c.bg,      c.violet, 'bold')
  call s:Hi('Visual',       'NONE',    c.sel)
  call s:Hi('Search',       c.bg,      c.yellow)
  call s:Hi('IncSearch',    c.bg,      c.orange, 'bold')
  call s:Hi('CurSearch',    c.bg,      c.orange, 'bold')
  call s:Hi('MatchParen',   c.pink,    '#3a2450', 'bold')
  call s:Hi('Pmenu',        c.fg,      '#15151f')
  call s:Hi('PmenuSel',     c.bg,      c.sky,    'bold')
  call s:Hi('PmenuSbar',    'NONE',    c.bg2)
  call s:Hi('PmenuThumb',   'NONE',    c.dim)
  call s:Hi('PopupBorder',  c.dim,     '#15151f')
  call s:Hi('WildMenu',     c.bg,      c.yellow, 'bold')
  call s:Hi('QuickFixLine', 'NONE',    c.sel)
  call s:Hi('qfFileName',   c.violet)
  call s:Hi('qfLineNr',     c.dim)
  call s:Hi('Directory',    c.sky)
  call s:Hi('Title',        c.violet,  'NONE',   'bold')
  call s:Hi('ErrorMsg',     c.red,     'NONE',   'bold')
  call s:Hi('WarningMsg',   c.yellow)
  call s:Hi('ModeMsg',      c.green,   'NONE',   'bold')
  call s:Hi('MoreMsg',      c.green)
  call s:Hi('Question',     c.green)
  call s:Hi('Todo',         c.bg,      c.yellow, 'bold')
  call s:Hi('Error',        '#ffffff', '#b3243f')
  call s:Hi('Underlined',   c.sky,     'NONE',   'underline')
  call s:Hi('Conceal',      c.dim)

  " --- Couleurs du terminal intégré ---
  let g:terminal_ansi_colors = [
        \ c.bg1,    c.red,    c.green,  c.yellow,
        \ c.sky,    c.violet, c.cyan,   c.fg2,
        \ c.dim,    c.red,    c.green,  c.yellow,
        \ c.blue,   c.pink,   c.cyan,   c.fg,
        \ ]
  call s:Hi('Terminal',     c.fg,      c.bg)

  " --- Diff (revue de code) ---
  call s:Hi('DiffAdd',      'NONE',    '#0f3d22')
  call s:Hi('DiffChange',   'NONE',    '#1b2a4a')
  call s:Hi('DiffDelete',   '#7a2a3a', '#3a1520')
  call s:Hi('DiffText',     'NONE',    '#2f5fb3', 'bold')

  " --- Orthographe ---
  call s:Hi('SpellBad',     'NONE', 'NONE', 'undercurl')
  call s:Hi('SpellCap',     'NONE', 'NONE', 'undercurl')
  call s:Hi('SpellRare',    'NONE', 'NONE', 'undercurl')
  call s:Hi('SpellLocal',   'NONE', 'NONE', 'undercurl')
  execute 'highlight SpellBad   guisp=' . c.red
  execute 'highlight SpellCap   guisp=' . c.yellow
  execute 'highlight SpellRare  guisp=' . c.pink
  execute 'highlight SpellLocal guisp=' . c.cyan
endfunction

augroup custom_colors
  autocmd!
  autocmd ColorScheme * call s:Highlights()
augroup END

silent! colorscheme default
call s:Highlights()

" --------------------------------------------------------------
" 3. Syntaxe enrichie (Python / C / Go)
" --------------------------------------------------------------
" Ces règles s'ajoutent aux fichiers de syntaxe de Vim. Elles sont de
" premier niveau : elles ne s'appliquent jamais dans un commentaire ni
" dans une chaîne.
function! s:PythonSyntax() abort
  silent! syntax clear pythonFunction
  silent! syntax clear pythonClass
  syntax match pyVariable  +\<\h\w*\>\%(['"]\)\@!+
  syntax match pyConstant  +\<_*\u[A-Z0-9_]\+\>\%(['"]\)\@!+
  syntax match pyCall      +\<\h\w*\>\ze\s*(+
  syntax match pyClassUse  +\<_*\u\w*\l\w*\>\%(['"]\)\@!+
  syntax match pyClassName +\<class\s\+\zs\h\w*+
  syntax match pyClassBase +\%(\<class\s\+\h\w*\s*([^)]*\)\@80<=\<\h\w*\>\%(\s*=\)\@!+
  syntax match pyDunder    +\<__\h\w*__\>+
  syntax match pyOperator  "[-+*/%=<>!&^~\x7c]\+"
  syntax keyword pyBuiltinType int float str bool bytes bytearray complex list tuple dict set frozenset object type range slice memoryview
  syntax keyword pyBool True False None
  syntax keyword pySelf self cls
endfunction

function! s:CSyntax() abort
  syntax match cVariable    +\<\h\w*\>\%(['"]\)\@!+
  syntax match cMacroConst  +\<_*\u[A-Z0-9_]\+\>\%(['"]\)\@!+
  syntax match cCustomFunc  +\<\h\w*\>\ze\s*(+
  syntax match cUserType    +\<[tseu]_\w\+\>+
  syntax match cStructName  +\<\%(struct\|union\|enum\)\s\+\zs\h\w*+
  syntax match cOpSym       "[-+*%=<>!&^~\x7c]\+"
  syntax match cIncludeKw   +^\s*\zs\%(#\|%:\)\s*include\>+
  syntax match cIncludePath +\%(include\s*\)\@<=[<"][^>"]*[>"]+
  syntax keyword cMacroConst NULL
endfunction

function! s:GoSyntax() abort
  " Dans les commentaires : liens de doc [Nom], [pkg.Nom] et `code`
  syntax match goDocLink +\[\*\=\%(\h\w*\.\)*\h\w*\]+ contained containedin=goComment
  syntax match goDocCode +`[^`]\+`+ contained containedin=goComment
  " Directives //go:embed, //go:noinline... (//go:build et //go:generate
  " sont déjà gérées par syntax/go.vim)
  syntax match goDirective +^//go:\%(build\|generate\)\@!\w\+.*$+
endfunction

augroup syntax_extras
  autocmd!
  autocmd Syntax python call s:PythonSyntax()
  autocmd Syntax c      call s:CSyntax()
  autocmd Syntax go     call s:GoSyntax()
augroup END

function! s:SynStack() abort
  let ids = synstack(line('.'), col('.'))
  let names = empty(ids) ? 'aucun groupe' : join(map(copy(ids), 'synIDattr(v:val, "name")'), ' > ')
  let final = synIDattr(synIDtrans(synID(line('.'), col('.'), 1)), 'name')
  echo names . '  →  ' . final
endfunction
command! SynGroup call s:SynStack()

" --------------------------------------------------------------
" 4. Paramètres cohérents (Go / Python / C)
" --------------------------------------------------------------
" Le récepteur Go et les paramètres d'une fonction gardent leur couleur
" (bleu italique) partout dans le corps de la fonction, pas seulement dans
" la signature. On ne colore ni les commentaires, ni les chaînes, ni les
" champs (x.p, x->p), ni les clés ({p: 1} en Go, f(p=1) en Python).
let s:pas_locaux = 'comment\|string\|character\|docstring\|doclink\|doccode'
      \ . '\|formatspecifier\|todo\|quotes\|escape'

" Contenu de la parenthèse qui commence à l'indice i de s, et indice suivant
function! s:Parenthese(s, i) abort
  let prof = 0
  for j in range(a:i, len(a:s) - 1)
    if a:s[j] ==# '('
      let prof += 1
    elseif a:s[j] ==# ')'
      let prof -= 1
      if prof == 0
        return [a:s[a:i + 1 : j - 1], j + 1]
      endif
    endif
  endfor
  return ['', -1]
endfunction

" Découpe "a, b int, c []string" aux virgules de premier niveau
function! s:Morceaux(liste) abort
  let items = []
  let [prof, debut] = [0, 0]
  for i in range(len(a:liste))
    let ch = a:liste[i]
    if ch =~# '[([{]'
      let prof += 1
    elseif ch =~# '[)\]}]'
      let prof -= 1
    elseif ch ==# ',' && prof == 0
      call add(items, trim(a:liste[debut : i - 1]))
      let debut = i + 1
    endif
  endfor
  call add(items, trim(a:liste[debut :]))
  return filter(items, '!empty(v:val)')
endfunction

" Go : "a, b int" -> [a, b] ; "int, string" (types seuls) -> []
function! s:NomsGo(liste) abort
  let items = s:Morceaux(a:liste)
  if empty(filter(copy(items), 'v:val =~# ''^\h\w*\s\+\S'''))
    return []
  endif
  return filter(map(items, 'matchstr(v:val, ''^\h\w*'')'), 'v:val !=# "_"')
endfunction

" Python : "self, a, b=1, *args, c: int = 2, **kw" -> [a, b, args, c, kw]
function! s:NomsPython(liste) abort
  let noms = map(s:Morceaux(a:liste), 'matchstr(v:val, ''^\*\{0,2}\zs\h\w*'')')
  return filter(noms, 'v:val !~# ''^\%(self\|cls\)\=$''')
endfunction

" C : "int a, char **argv, void (*f)(int)" -> [a, argv, f] ; "void" -> []
function! s:NomsC(liste) abort
  let noms = []
  for item in s:Morceaux(a:liste)
    if item =~# '^\s*void\s*$' || item =~# '\.\.\.'
      continue
    elseif item =~# '('
      call add(noms, matchstr(item, '(\s*\*\s*\zs\h\w*'))
    else
      call add(noms, matchstr(item, '\h\w*\ze\s*\%(\[[^]]*\]\s*\)*$'))
    endif
  endfor
  return filter(noms, '!empty(v:val)')
endfunction

" Chaque fonction : [ligne de début, fin de signature, fin du corps, noms]
function! s:FonctionsGo() abort
  let res = []
  let [l, fin] = [1, line('$')]
  while l <= fin
    if getline(l) !~# '^func\>'
      let l += 1
      continue
    endif
    let s = l
    while s < fin && getline(s) !~# '[{}]\s*$'
      let s += 1
    endwhile
    let sig = join(getline(l, s), ' ')
    " gofmt ferme une fonction par "}" en colonne 1 (ou sur la même ligne)
    let e = s
    if getline(s) !~# '}\s*$'
      while e < fin && getline(e) !~# '^}'
        let e += 1
      endwhile
    endif
    let noms = []
    let i = matchend(sig, '^func\s*')
    if sig[i] ==# '('
      let [recv, i] = s:Parenthese(sig, i)
      call extend(noms, s:NomsGo(recv))
    endif
    let i = match(sig, '(', i)
    if i >= 0
      let [params, i] = s:Parenthese(sig, i)
      call extend(noms, s:NomsGo(params))
      let j = matchend(sig, '^\s*(', i)   " résultats nommés
      if j >= 0
        call extend(noms, s:NomsGo(s:Parenthese(sig, j - 1)[0]))
      endif
    endif
    call add(res, [l, s, e, noms])
    let l = e + 1
  endwhile
  return res
endfunction

function! s:FonctionsPython() abort
  let res = []
  let fin = line('$')
  for l in range(1, fin)
    let texte = getline(l)
    if texte !~# '^\s*\%(async\s\+\)\=def\s\+\h\w*\s*('
      continue
    endif
    let indent = indent(l)
    " signature : jusqu'à la parenthèse fermante
    let s = l
    let sig = texte
    while s < fin && s:Parenthese(sig, match(sig, '('))[1] < 0
      let s += 1
      let sig .= ' ' . getline(s)
    endwhile
    " corps : toutes les lignes plus indentées que le def
    let e = s
    while e < fin && (getline(e + 1) =~# '^\s*$' || indent(e + 1) > indent)
      let e += 1
    endwhile
    let noms = s:NomsPython(s:Parenthese(sig, match(sig, '('))[0])
    call add(res, [l, s, e, noms])
  endfor
  return res
endfunction

function! s:FonctionsC() abort
  let res = []
  let [l, fin] = [1, line('$')]
  while l <= fin
    let texte = getline(l)
    " définition : en colonne 1, un nom suivi de "(", pas de ";" final
    if texte !~# '^\h.*\<\h\w*\s*(' || texte =~# '^\s*#' || texte =~# ';\s*$'
          \ || texte =~# '^\%(typedef\|struct\|enum\|union\)\>.*{\s*$'
      let l += 1
      continue
    endif
    let s = l
    let sig = texte
    while s < fin && s:Parenthese(sig, match(sig, '('))[1] < 0
      let s += 1
      let sig .= ' ' . getline(s)
    endwhile
    " le corps commence par "{" en fin de signature ou sur la ligne suivante
    let ouvre = sig =~# '{\s*$' ? s : (getline(s + 1) =~# '^{' ? s + 1 : 0)
    if !ouvre
      let l = s + 1
      continue
    endif
    let e = ouvre
    while e < fin && getline(e) !~# '^}'
      let e += 1
    endwhile
    call add(res, [l, s, e, s:NomsC(s:Parenthese(sig, match(sig, '('))[0])])
    let l = e + 1
  endwhile
  return res
endfunction

function! s:Exclu(ft, texte, deb, fin, signature) abort
  if a:deb > 0 && a:texte[a:deb - 1] ==# '.'
    return 1
  endif
  let apres = a:texte[a:fin :]
  if a:ft ==# 'go'
    return apres =~# '^\s*:\%([^=]\|$\)'
  elseif a:ft ==# 'python'
    return !a:signature && apres =~# '^=[^=]'
  elseif a:ft ==# 'c'
    return a:deb > 1 && a:texte[a:deb - 2 : a:deb - 1] ==# '->'
  endif
  return 0
endfunction

function! s:EffacerLocaux() abort
  for id in get(w:, 'locaux_ids', [])
    silent! call matchdelete(id)
  endfor
  let w:locaux_ids = []
endfunction

function! s:Locaux() abort
  let ft = &filetype
  if index(['go', 'python', 'c'], ft) < 0 || line('$') > 5000
    if !empty(get(w:, 'locaux_ids', []))
      call s:EffacerLocaux()
      let w:locaux_cle = ''
    endif
    return
  endif
  let cle = bufnr('%') . ':' . b:changedtick
  if get(w:, 'locaux_cle', '') ==# cle
    return
  endif
  call s:EffacerLocaux()
  let w:locaux_cle = cle
  let fonctions = ft ==# 'go' ? s:FonctionsGo()
        \ : ft ==# 'python' ? s:FonctionsPython() : s:FonctionsC()
  let positions = []
  for [debut, finsig, fin, noms] in fonctions
    for nom in uniq(sort(noms))
      let motif = '\C\<' . nom . '\>'
      for lnum in range(debut, fin)
        let texte = getline(lnum)
        let [_, deb, f] = matchstrpos(texte, motif)
        while deb >= 0
          if !s:Exclu(ft, texte, deb, f, lnum <= finsig)
                \ && synIDattr(synID(lnum, deb + 1, 0), 'name') !~? s:pas_locaux
            call add(positions, [lnum, deb + 1, f - deb])
          endif
          let [_, deb, f] = matchstrpos(texte, motif, f)
        endwhile
      endfor
    endfor
  endfor
  " priorité -1 : la surbrillance de recherche reste au-dessus
  while !empty(positions)
    call add(w:locaux_ids, matchaddpos('XSelf', positions[:7], -1))
    let positions = positions[8:]
  endwhile
endfunction

augroup params_coherents
  autocmd!
  autocmd BufWinEnter,WinEnter,TextChanged,InsertLeave,FileType *
        \ call s:Locaux()
augroup END

" --------------------------------------------------------------
" 5. Réglages par langage
" --------------------------------------------------------------
function! s:SetupMakeprg() abort
  if &filetype ==# 'python'
    if executable('ruff')
      setlocal makeprg=ruff\ check\ --output-format=concise\ %:S
    elseif executable('flake8')
      setlocal makeprg=flake8\ %:S
    else
      setlocal makeprg=python3\ -m\ py_compile\ %:S
    endif
    setlocal errorformat=%f:%l:%c:\ %m,%f:%l:\ %m,%-G%.%#
  elseif &filetype ==# 'c'
    setlocal makeprg=cc\ -Wall\ -Wextra\ -Werror\ -fsyntax-only\ %:S
  endif
endfunction

augroup filetype_settings
  autocmd!
  autocmd FileType * setlocal formatoptions-=o
  autocmd FileType python
        \ setlocal expandtab tabstop=4 shiftwidth=4 softtabstop=4
        \ colorcolumn=80 foldmethod=indent foldnestmax=3 commentstring=#\ %s |
        \ call s:SetupMakeprg()
  autocmd FileType c
        \ setlocal noexpandtab tabstop=4 shiftwidth=4 softtabstop=0
        \ cindent cinoptions=:0,l1,g0,t0,(0,W4
        \ colorcolumn=81 commentstring=/*\ %s\ */ |
        \ call s:SetupMakeprg()
  autocmd FileType go
        \ setlocal noexpandtab tabstop=4 shiftwidth=4 softtabstop=0
        \ colorcolumn=81 textwidth=80 formatoptions=cqrj
        \ commentstring=//\ %s |
        \ call s:GoBufferSetup()
  autocmd FileType gomod,gowork setlocal noexpandtab tabstop=4 shiftwidth=4
  autocmd FileType make
        \ setlocal noexpandtab tabstop=8 shiftwidth=8 softtabstop=0
        \ commentstring=#\ %s
  autocmd FileType gitcommit
        \ setlocal spell textwidth=72 colorcolumn=51,73
augroup END

" Un buffer vide sans nom (laissé par :tabnew, :new...) disparaît dès
" qu'on le quitte, au lieu d'encombrer la barre des buffers. Dès qu'on y
" tape quelque chose ou qu'on lui donne un nom, il redevient normal.
function! s:BufferVide() abort
  if &buftype !=# '' || !empty(bufname('%'))
    return
  endif
  let vide = !&modified && line('$') == 1 && getline(1) ==# ''
  let &l:bufhidden = vide ? 'wipe' : ''
endfunction
augroup buffers_vides
  autocmd!
  autocmd BufEnter,BufLeave,TextChanged,TextChangedI * call s:BufferVide()
  autocmd BufFilePost,BufWritePost * if &bufhidden ==# 'wipe' && &buftype ==# ''
        \ | setlocal bufhidden= | endif
augroup END

augroup active_cursorline
  autocmd!
  autocmd WinEnter,BufEnter * if &buftype !=# 'terminal' | setlocal cursorline | endif
  autocmd WinLeave * setlocal nocursorline
augroup END

augroup auto_reload
  autocmd!
  autocmd FocusGained,BufEnter,CursorHold * silent! checktime
  autocmd VimResized * wincmd =
augroup END

augroup remember_position
  autocmd!
  autocmd BufReadPost *
    \ if &filetype !~# 'gitcommit' && line("'\"") > 1 && line("'\"") <= line("$") |
    \   execute "normal! g`\"" |
    \ endif
augroup END

" --------------------------------------------------------------
" 6. Go
" --------------------------------------------------------------
" Racine du module : le dossier qui contient go.mod (sinon celui du fichier)
function! s:GoRoot() abort
  let mod = findfile('go.mod', expand('%:p:h') . ';')
  return empty(mod) ? expand('%:p:h') : fnamemodify(mod, ':p:h')
endfunction

" Passe le buffer dans un filtre (gofmt, black...). Ne touche à rien en cas
" d'erreur ; renvoie le message d'erreur, ou '' si tout va bien.
function! s:FilterBuffer(cmd, join_undo) abort
  let before = getline(1, '$')
  let out = systemlist(a:cmd, before)
  if v:shell_error
    return substitute(get(out, 0, 'erreur inconnue'), '^<standard input>', 'ligne', '')
  endif
  if out ==# before
    return ''
  endif
  let view = winsaveview()
  if a:join_undo
    silent! undojoin
  endif
  call setline(1, out)
  if line('$') > len(out)
    silent execute (len(out) + 1) . ',$delete _'
  endif
  call winrestview(view)
  return ''
endfunction

function! s:GoFormatter() abort
  return executable('goimports') ? 'goimports'
        \ : executable('gofmt') ? 'gofmt' : ''
endfunction

" goimports (sinon gofmt) à chaque enregistrement
function! s:GoFmtOnSave() abort
  let cmd = s:GoFormatter()
  if !get(g:, 'go_fmt_on_save', 1) || empty(cmd)
    return
  endif
  let err = s:FilterBuffer(cmd, 1)
  if !empty(err)
    " affiché après le message « written » de Vim, sinon il l'écraserait
    let s:gofmt_err = 'gofmt : ' . err
    call timer_start(10, function('s:ShowGoFmtErr'))
  endif
endfunction

function! s:ShowGoFmtErr(...) abort
  echohl WarningMsg | echomsg s:gofmt_err | echohl None
endfunction

function! s:ToggleGoFmt() abort
  let g:go_fmt_on_save = !get(g:, 'go_fmt_on_save', 1)
  echo 'gofmt à l''enregistrement : ' . (g:go_fmt_on_save ? 'activé' : 'désactivé')
endfunction

" Lance une commande depuis la racine du module et remplit la quickfix
function! s:GoMake(cmd, titre) abort
  silent! update
  let root = s:GoRoot()
  let cwd = getcwd()
  let [mp, efm] = [&l:makeprg, &l:errorformat]
  let &l:makeprg = a:cmd
  let &l:errorformat = 'vet: %f:%l:%c: %m,%f:%l:%c: %m,%f:%l: %m,%-G%.%#'
  try
    execute 'lcd ' . fnameescape(root)
    silent make!
  finally
    execute 'lcd ' . fnameescape(cwd)
    let [&l:makeprg, &l:errorformat] = [mp, efm]
  endtry
  redraw!
  call s:ResumeQuickfix(a:titre)
endfunction

function! s:GoLint() abort
  if executable('golangci-lint')
    call s:GoMake('golangci-lint run ./...', 'golangci-lint')
  else
    call s:GoMake('go vet ./...', 'go vet')
  endif
endfunction

" Tests dans un terminal en bas. pkg = './...' pour tout, '.' pour le
" package du fichier courant.
function! s:GoTest(pkg) abort
  silent! update
  let dir = a:pkg ==# '.' ? expand('%:p:h') : s:GoRoot()
  call s:NouveauTerminal('botright', dir, 'go test ' . a:pkg)
endfunction

" K : documentation (go doc) du mot sous le curseur, dans une bulle
function! s:GoDoc() abort
  let isk = &l:iskeyword
  setlocal iskeyword+=.
  let mot = expand('<cword>')
  let &l:iskeyword = isk
  let mot = substitute(mot, '^\.\+\|\.\+$', '', 'g')
  if empty(mot)
    return
  endif
  " depuis le dossier du fichier : Couleur, Partie.Jouer, fmt.Sprintf...
  let out = systemlist('cd ' . shellescape(expand('%:p:h')) . ' && go doc '
        \ . shellescape(mot) . ' 2>&1')
  if exists('*popup_atcursor')
    call popup_atcursor(out, {
          \ 'title': ' go doc ' . mot . ' ',
          \ 'border': [], 'padding': [0, 1, 0, 1],
          \ 'borderchars': ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
          \ 'maxheight': 25, 'maxwidth': 90, 'scrollbar': 1,
          \ 'highlight': 'Pmenu', 'borderhighlight': ['PopupBorder'],
          \ })
  else
    echo join(out, "\n")
  endif
endfunction

" Mange l'espace qui a déclenché une abréviation (voir :help abbreviations)
function! s:EatSpace() abort
  let c = nr2char(getchar(0))
  return c =~# '\s' ? '' : c
endfunction

function! s:GoBufferSetup() abort
  nnoremap <buffer> <silent> K :call <SID>GoDoc()<CR>
  " iferr + Espace : bloc if err != nil { return err }
  inoreabbrev <buffer> <silent> iferr if err != nil {<CR>return err<CR>}<Up><End><C-R>=<SID>EatSpace()<CR>
  augroup go_fmt_buffer
    autocmd! * <buffer>
    autocmd BufWritePre <buffer> call s:GoFmtOnSave()
  augroup END
endfunction

command! GoBuild   call s:GoMake('go build ./...', 'go build')
command! GoVet     call s:GoMake('go vet ./...', 'go vet')
command! GoLint    call s:GoLint()
command! GoTest    call s:GoTest('./...')
command! GoTestPkg call s:GoTest('.')
nnoremap <silent> <leader>cb :GoBuild<CR>
nnoremap <silent> <leader>ct :GoTest<CR>
nnoremap <silent> <leader>cT :GoTestPkg<CR>
nnoremap <silent> <leader>uf :call <SID>ToggleGoFmt()<CR>

" --------------------------------------------------------------
" 7. Barre d'état (couleur selon le mode, branche git)
" --------------------------------------------------------------
let s:modes = {
      \ 'n': 'NORMAL', 'i': 'INSERT', 'R': 'REPLACE', 'v': 'VISUAL',
      \ 'V': 'V-LINE', "\<C-v>": 'V-BLOCK', 'c': 'COMMAND', 't': 'TERMINAL',
      \ 's': 'SELECT', 'S': 'S-LINE',
      \ }
let s:mode_colors = {
      \ 'n': s:c.violet, 'i': s:c.green, 'R': s:c.red, 'v': s:c.orange,
      \ 'V': s:c.orange, "\<C-v>": s:c.orange, 'c': s:c.yellow,
      \ 't': s:c.cyan, 's': s:c.pink, 'S': s:c.pink,
      \ }

function! StlMode() abort
  return get(s:modes, mode()[0], toupper(mode()))
endfunction

function! StlWarn() abort
  if &buftype !=# ''
    return ''
  endif
  if get(b:, 'stl_tick', -1) != b:changedtick
    let b:stl_tick = b:changedtick
    let b:stl_warn = search('\s\+$', 'nw') ? ' ␣ fin de ligne ' : ''
  endif
  return b:stl_warn
endfunction

" Branche git du fichier, recalculée en entrant dans le buffer, au retour
" du focus et après une commande :! (git switch...)
function! s:UpdateBranch() abort
  if &buftype !=# '' || !executable('git')
    let b:git_branch = ''
    return
  endif
  let dir = expand('%:p:h')
  let out = isdirectory(dir)
        \ ? systemlist('git -C ' . shellescape(dir) . ' branch --show-current 2>/dev/null')
        \ : []
  let b:git_branch = v:shell_error || empty(out) ? '' : out[0]
endfunction
augroup git_branch
  autocmd!
  autocmd BufEnter,FocusGained,ShellCmdPost * call s:UpdateBranch()
augroup END

function! StlBranch() abort
  let b = get(b:, 'git_branch', '')
  return empty(b) ? '' : ' ⎇ ' . b . ' '
endfunction

function! StatusLine() abort
  if g:statusline_winid != win_getid()
    return ' %f %m%=%l:%c '
  endif
  let left = '%#StlMode# %{StlMode()} %#StlBranch#%{StlBranch()}%#StatusLine# %f %m%r%h%w'
  let right = '%=%{&filetype} │ %{&fileencoding !=# "" ? &fileencoding : &encoding}'
        \ . ' │ %{&fileformat} %#StlWarn#%{StlWarn()}%#StlPos# %l:%c  %p%% '
  return left . right
endfunction
set statusline=%!StatusLine()

function! s:ModeColor() abort
  let m = get(v:event, 'new_mode', mode())[0]
  let col = get(s:mode_colors, m, s:c.violet)
  execute 'highlight StlMode guibg=' . col . ' ctermbg=' . s:Cterm(col)
  redrawstatus
endfunction
if exists('##ModeChanged')
  augroup mode_color
    autocmd!
    autocmd ModeChanged * call s:ModeColor()
  augroup END
endif

" --------------------------------------------------------------
" 8. Mappings de base
" --------------------------------------------------------------
let mapleader = " "
nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>
nnoremap <silent> <leader>h :nohlsearch<CR>
nnoremap Q <nop>
nnoremap Y y$

nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz
nnoremap n nzzzv
nnoremap N Nzzzv
nnoremap * *zzzv
nnoremap # #zzzv

vnoremap < <gv
vnoremap > >gv

vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv

xnoremap * "zy/\V<C-r>=escape(@z, '/\')<CR><CR>

" Remplacer le mot sous le curseur (ou la sélection), avec confirmation
nnoremap <leader>s :%s/\<<C-r><C-w>\>//gc<Left><Left><Left>
xnoremap <leader>s "zy:%s/\V<C-r>=escape(@z, '/\')<CR>//gc<Left><Left><Left>

command! -bang W  write<bang>
command! -bang Q  quit<bang>
command! -bang Wq wq<bang>
command! -bang WQ wq<bang>
command! Sudow execute 'write !sudo tee % >/dev/null' | edit!

function! s:Reindent() abort
  let view = winsaveview()
  keepjumps normal! gg=G
  call winrestview(view)
endfunction
nnoremap <silent> <leader>i :call <SID>Reindent()<CR>

" --------------------------------------------------------------
" 9. Buffers et onglets
" --------------------------------------------------------------
" Barre du haut : les buffers à gauche, les onglets à droite (s'il y en a
" plusieurs). Les buffers défilent pour toujours montrer le buffer courant.
set showtabline=2

function! s:BufferLabel(buf, tails) abort
  if empty(a:buf.name)
    return '[Sans nom]'
  endif
  let tail = fnamemodify(a:buf.name, ':t')
  if count(a:tails, tail) > 1
    return fnamemodify(a:buf.name, ':~:.')
  endif
  return tail
endfunction

function! s:VisibleRange(widths, current, largeur) abort
  let first = a:current
  let last = a:current
  let used = a:widths[a:current]
  let grew = 1
  while grew
    let grew = 0
    if last + 1 < len(a:widths) && used + a:widths[last + 1] <= a:largeur
      let last += 1
      let used += a:widths[last]
      let grew = 1
    endif
    if first > 0 && used + a:widths[first - 1] <= a:largeur
      let first -= 1
      let used += a:widths[first]
      let grew = 1
    endif
  endwhile
  return [first, last]
endfunction

function! BufferTabline() abort
  " onglets à droite : « 1 2 3 », l'onglet courant en violet
  let onglets = ''
  let largeur_onglets = 0
  if tabpagenr('$') > 1
    for t in range(1, tabpagenr('$'))
      let label = ' ' . t . ' '
      let onglets .= (t == tabpagenr() ? '%#TabPageSel#' : '%#TabPage#')
            \ . '%' . t . 'T' . label
      let largeur_onglets += strwidth(label)
    endfor
    let onglets = '%#TabLineFill#%=%#TabLineFill# onglets ' . onglets . '%T'
    let largeur_onglets += 9
  endif

  let buffers = getbufinfo({'buflisted': 1})
  if empty(buffers)
    return '%#TabLineFill#' . onglets
  endif
  let tails = map(copy(buffers), 'fnamemodify(v:val.name, ":t")')
  let labels = []
  for i in range(len(buffers))
    call add(labels, ' ' . (i + 1) . ':' . s:BufferLabel(buffers[i], tails)
          \ . (buffers[i].changed ? ' +' : '') . ' ')
  endfor
  let current = max([0, index(map(copy(buffers), 'v:val.bufnr'), bufnr('%'))])
  let largeur = max([10, &columns - largeur_onglets - 1])
  let [first, last] = s:VisibleRange(map(copy(labels), 'strwidth(v:val)'),
        \ current, largeur)
  let line = ''
  for i in range(first, last)
    let line .= buffers[i].bufnr == bufnr('%') ? '%#TabLineSel#' : '%#TabLine#'
    let line .= substitute(labels[i], '%', '%%', 'g')
  endfor
  return line . '%#TabLineFill#' . onglets
endfunction
set tabline=%!BufferTabline()

" Buffers
nnoremap <silent> L :bnext<CR>
nnoremap <silent> H :bprevious<CR>
nnoremap <silent> ]b :bnext<CR>
nnoremap <silent> [b :bprevious<CR>

function! GoToBuffer(n) abort
  let buffers = getbufinfo({'buflisted': 1})
  if a:n <= len(buffers)
    execute 'buffer' buffers[a:n - 1].bufnr
  endif
endfunction
for i in range(1, 9)
  execute 'nnoremap <silent> <leader>' . i . ' :call GoToBuffer(' . i . ')<CR>'
endfor

nnoremap <silent> <leader><leader> :silent! buffer #<CR>
nnoremap <leader>b :buffer<Space>
nnoremap <leader>B :ls<CR>:buffer<Space>

function! s:CloseBuffer() abort
  let cur = bufnr('%')
  if &modified
    echohl ErrorMsg
    echo 'Buffer modifié : sauvegarde (Espace+w) ou :bd!'
    echohl None
    return
  endif
  if !buflisted(cur)
    bdelete
    return
  endif
  if len(getbufinfo({'buflisted': 1})) > 1
    let alt = bufnr('#')
    if alt > 0 && alt != cur && buflisted(alt)
      buffer #
    else
      bprevious
    endif
  else
    enew
  endif
  if buflisted(cur)
    execute 'bdelete' cur
  endif
endfunction
nnoremap <silent> <leader>x :call <SID>CloseBuffer()<CR>

function! s:CloseOtherBuffers() abort
  let cur = bufnr('%')
  let skipped = 0
  for info in getbufinfo({'buflisted': 1})
    if info.bufnr == cur
      continue
    endif
    if info.changed
      let skipped += 1
    else
      execute 'bdelete' info.bufnr
    endif
  endfor
  if skipped
    echohl WarningMsg
    echo skipped . ' buffer(s) modifié(s) conservé(s)'
    echohl None
  endif
endfunction
nnoremap <silent> <leader>X :call <SID>CloseOtherBuffers()<CR>

" Onglets (Espace+t…)
nnoremap <silent> <leader>tn :tabnew<CR>
nnoremap <silent> <leader>tc :tabclose<CR>
nnoremap <silent> <leader>to :tab split<CR>
nnoremap <silent> <leader>tO :tabonly<CR>
nnoremap <silent> <leader>tl :tabnext<CR>
nnoremap <silent> <leader>th :tabprevious<CR>
nnoremap <silent> ]t :tabnext<CR>
nnoremap <silent> [t :tabprevious<CR>
nnoremap <silent> <leader>tL :silent! +tabmove<CR>
nnoremap <silent> <leader>tH :silent! -tabmove<CR>
for i in range(1, 9)
  execute 'nnoremap <silent> <leader>t' . i . ' :silent! tabnext ' . i . '<CR>'
endfor

" --------------------------------------------------------------
" 10. Fenêtres, terminal, explorateur
" --------------------------------------------------------------
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap <silent> <C-Up>    :resize +2<CR>
nnoremap <silent> <C-Down>  :resize -2<CR>
nnoremap <silent> <C-Left>  :vertical resize -2<CR>
nnoremap <silent> <C-Right> :vertical resize +2<CR>
nnoremap <silent> <leader>- :split<CR>
nnoremap <silent> <leader><Bar> :vsplit<CR>
nnoremap <silent> <leader>= <C-w>=

" Zoom : agrandit la fenêtre courante, puis restaure la disposition
function! s:Zoom() abort
  if exists('t:zoom_restore')
    execute t:zoom_restore
    unlet t:zoom_restore
  elseif winnr('$') > 1
    let t:zoom_restore = winrestcmd()
    resize
    vertical resize
  endif
endfunction
nnoremap <silent> <leader>z :call <SID>Zoom()<CR>

" Terminal : un nouveau terminal, hors de la barre des buffers, qui se
" ferme quand le shell se termine. pos = 'botright', 'vertical' ou 'tab'.
function! s:NouveauTerminal(pos, dir, ...) abort
  let opts = {'cwd': a:dir, 'term_finish': 'close', 'term_kill': 'term',
        \ 'curwin': 1}
  let vide = -1
  if a:pos ==# 'tab'
    tabnew
  elseif a:pos ==# 'vertical'
    botright vnew
  else
    botright new
    resize 12
  endif
  let vide = bufnr('%')
  if a:0
    " une commande (go test...) : la fenêtre reste ouverte pour lire
    call remove(opts, 'term_finish')
    let buf = term_start([&shell, '-c', a:1], opts)
  else
    let buf = term_start(&shell, opts)
  endif
  setlocal nobuflisted nonumber norelativenumber signcolumn=no nocursorline
  " le buffer vide créé par new / tabnew ne doit pas traîner
  if vide != buf && bufexists(vide) && empty(bufname(vide))
        \ && !getbufvar(vide, '&modified')
    silent! execute 'bwipeout ' . vide
  endif
  return buf
endfunction

function! s:DossierCourant() abort
  let dir = expand('%:p:h')
  return &buftype ==# '' && isdirectory(dir) ? dir : getcwd()
endfunction

" Espace+T : ouvre / ferme toujours le même terminal en bas
function! s:BasculeTerminal() abort
  let buf = get(g:, 'terminal_bas', -1)
  let vivant = buf > 0 && bufexists(buf) && term_getstatus(buf) =~# 'running'
  if vivant
    let win = bufwinid(buf)
    if win != -1
      execute win_id2win(win) . 'hide'
      return
    endif
    execute 'botright sbuffer ' . buf
    resize 12
    setlocal nobuflisted
    if term_getstatus(buf) =~# 'normal'
      call feedkeys('i', 'n')
    endif
    return
  endif
  let g:terminal_bas = s:NouveauTerminal('botright', s:DossierCourant())
endfunction

nnoremap <silent> <leader>T :call <SID>BasculeTerminal()<CR>
nnoremap <silent> <leader>tv :call <SID>NouveauTerminal('vertical', <SID>DossierCourant())<CR>
nnoremap <silent> <leader>tt :call <SID>NouveauTerminal('tab', <SID>DossierCourant())<CR>
tnoremap <Esc><Esc> <C-w>N
tnoremap <C-h> <C-w>h
tnoremap <C-j> <C-w>j
tnoremap <C-k> <C-w>k
tnoremap <C-l> <C-w>l

function! s:NetrwMaps() abort
  nnoremap <buffer> <silent> <C-h> <C-w>h
  nnoremap <buffer> <silent> <C-l> <C-w>l
endfunction
augroup netrw_maps
  autocmd!
  autocmd FileType netrw call s:NetrwMaps()
augroup END

nnoremap <silent> <leader>e :Lexplore<CR>
nnoremap <silent> - :Explore<CR>
let g:netrw_liststyle = 3
let g:netrw_banner = 0
let g:netrw_winsize = 25
let g:netrw_browse_split = 4
let g:netrw_list_hide = '\.o$,\.pyc$,__pycache__'

" --------------------------------------------------------------
" 11. Find (fichiers) et grep (texte)
" --------------------------------------------------------------
set path=.,**
set wildignore+=*/node_modules/*,*/.git/*,*/venv/*,*/.venv/*,*/__pycache__/*
set wildignore+=*.o,*.a,*.so,*.pyc,*/bin/*,coverage.*

nnoremap <leader>ff :find<Space>
nnoremap <leader>fs :sfind<Space>
nnoremap <leader>fv :vertical sfind<Space>
nnoremap <leader>ft :tabfind<Space>
nnoremap <leader>fr :browse oldfiles<CR>

if exists('+findfunc')
  let s:project_files = []
  let s:find_max_depth = 6
  let s:find_ignore = ['.git', 'node_modules', 'venv', '.venv', '__pycache__', 'bin']
  function! s:ListProjectFiles() abort
    if executable('rg')
      let cmd = 'rg --files --hidden --max-depth ' . s:find_max_depth
      for pat in map(copy(s:find_ignore), '"!" . v:val') + ['!*.o', '!*.pyc']
        let cmd .= ' --glob ' . shellescape(pat)
      endfor
      let found = systemlist(cmd)
      if v:shell_error == 0
        return found
      endif
    endif
    let files = []
    for depth in range(1, s:find_max_depth)
      call extend(files, glob(repeat('*/', depth - 1) . '*', 0, 1))
    endfor
    let motif = '\%(^\|/\)\%(' . join(map(copy(s:find_ignore), 'escape(v:val, ".")'), '\|')
          \ . '\)/\|\.\%(o\|pyc\)$'
    return filter(files, '!isdirectory(v:val) && v:val !~# motif')
  endfunction
  function! s:FuzzyFind(cmdarg, cmdcomplete) abort
    if empty(s:project_files)
      let s:project_files = s:ListProjectFiles()
    endif
    if empty(a:cmdarg)
      return s:project_files
    endif
    return matchfuzzy(s:project_files, a:cmdarg)
  endfunction
  let s:find_wildmode = exists('*wildtrigger') ? 'noselect:full' : 'full'
  function! s:OnFindCmdline() abort
    if getcmdline() !~# '^\s*\%(vert\%[ical]\s\+\)\=\%(s\|tab\)\=fin\%[d]\s'
      return
    endif
    let &wildmode = s:find_wildmode
    if exists('*wildtrigger')
      call wildtrigger()
    endif
  endfunction
  set findfunc=s:FuzzyFind
  augroup fuzzy_find
    autocmd!
    autocmd CmdlineEnter : let s:project_files = [] | let s:saved_wildmode = &wildmode
    autocmd CmdlineChanged : call s:OnFindCmdline()
    autocmd CmdlineLeave : let &wildmode = s:saved_wildmode
  augroup END
endif

if executable('rg')
  set grepprg=rg\ --vimgrep\ --smart-case
  set grepformat=%f:%l:%c:%m
else
  set grepprg=grep\ -rnIH\ --exclude-dir=.git\ --exclude-dir=node_modules\ --exclude-dir=venv\ --exclude-dir=.venv\ --exclude-dir=__pycache__\ --exclude-dir=bin\ $*\ .
  set grepformat=%f:%l:%m
endif

"" Recherche : mode 'mot' (mot entier), 'litteral' (texte exact) ou 'regex'
function! s:Grep(texte, mode) abort
  if empty(a:texte)
    return
  endif
  let rg = executable('rg')
  let options = {'mot': '-w', 'litteral': '-F', 'regex': rg ? '' : '-E'}[a:mode]
  " shellescape(…, 1) protège % et #, escape() protège | pour :grep
  execute 'silent grep! ' . options . ' -- ' . escape(shellescape(a:texte, 1), '|')
  redraw!
  call s:ResumeQuickfix('grep « ' . a:texte . ' »')
endfunction
nnoremap <leader>g :silent grep!<Space>
nnoremap <silent> <leader>G :call <SID>Grep(expand('<cword>'), 'mot')<CR>
xnoremap <silent> <leader>g "zy:call <SID>Grep(@z, 'litteral')<CR>
command! Todo call s:Grep('TODO|FIXME|XXX|HACK', 'regex')

" Quickfix : s'ouvre seule s'il y a des résultats
function! s:ResumeQuickfix(titre) abort
  let n = len(filter(getqflist(), 'v:val.valid'))
  if n
    botright copen
    wincmd p
    echohl WarningMsg | echo a:titre . ' : ' . n . ' résultat(s) (]q / [q)' | echohl None
  else
    cclose
    echo '✔ ' . a:titre . ' : rien à signaler'
  endif
endfunction

augroup quickfix_auto
  autocmd!
  autocmd QuickFixCmdPost [^l]* botright cwindow | redraw!
  autocmd QuickFixCmdPost l* lwindow | redraw!
augroup END
nnoremap <silent> ]q :cnext<CR>
nnoremap <silent> [q :cprevious<CR>
nnoremap <silent> <leader>co :botright copen<CR>
nnoremap <silent> <leader>cc :cclose<CR>

set tags=./tags;,tags
function! s:Ctags() abort
  if !executable('ctags')
    echohl ErrorMsg | echo 'ctags introuvable (installer universal-ctags)' | echohl None
    return
  endif
  call system('ctags -R .')
  echo 'tags régénéré'
endfunction
command! Ctags call s:Ctags()

" --------------------------------------------------------------
" 12. Code : commenter, formater, lancer, linter
" --------------------------------------------------------------
function! s:ToggleComment() range abort
  let parts = split(&commentstring, '%s', 1)
  if len(parts) < 2
    echo 'Pas de commentstring pour ce type de fichier'
    return
  endif
  let l = trim(parts[0])
  let r = trim(parts[1])
  let lnums = range(a:firstline, a:lastline)
  let pat = '^\s*\V' . escape(l, '\')
  let all = 1
  for n in lnums
    let t = getline(n)
    if t =~# '\S' && t !~# pat
      let all = 0
      break
    endif
  endfor
  for n in lnums
    let t = getline(n)
    if t !~# '\S'
      continue
    endif
    if all
      let t = substitute(t, '^\(\s*\)\V' . escape(l, '\') . '\m \=', '\1', '')
      if !empty(r)
        let t = substitute(t, '\m \=\V' . escape(r, '\') . '\m\s*$', '', '')
      endif
    else
      let ind = matchstr(t, '^\s*')
      let t = ind . l . ' ' . strpart(t, len(ind)) . (empty(r) ? '' : ' ' . r)
    endif
    call setline(n, t)
  endfor
endfunction
nnoremap <silent> <leader>/ :call <SID>ToggleComment()<CR>
xnoremap <silent> <leader>/ :call <SID>ToggleComment()<CR>
nnoremap <silent> gcc :call <SID>ToggleComment()<CR>
xnoremap <silent> gc :call <SID>ToggleComment()<CR>

function! s:Format() abort
  let cmd = ''
  if &filetype ==# 'python'
    if executable('ruff')
      let cmd = 'ruff format -q --stdin-filename ' . shellescape(expand('%:p')) . ' -'
    elseif executable('black')
      let cmd = 'black -q -'
    endif
  elseif &filetype ==# 'c'
    if executable('c_formatter_42')
      let cmd = 'c_formatter_42'
    elseif executable('clang-format')
      let name = empty(expand('%:t')) ? 'a.c' : expand('%:t')
      let cmd = 'clang-format --assume-filename=' . shellescape(name)
    endif
  elseif &filetype ==# 'go'
    let cmd = s:GoFormatter()
  endif
  if empty(cmd)
    echohl WarningMsg
    echo 'Aucun formateur installé pour « ' . &filetype . ' » (voir README)'
    echohl None
    return
  endif
  let tick = b:changedtick
  let err = s:FilterBuffer(cmd, 0)
  if !empty(err)
    echohl ErrorMsg | echo 'Formateur en erreur : ' . err | echohl None
  elseif b:changedtick == tick
    echo 'Déjà formaté'
  endif
endfunction
command! Format call s:Format()
nnoremap <silent> <leader>cf :call <SID>Format()<CR>

function! s:Run(args) abort
  if expand('%') ==# ''
    echo 'Buffer sans nom'
    return
  endif
  silent! update
  let f = shellescape(expand('%:p'), 1)
  let a = empty(a:args) ? '' : ' ' . a:args
  if &filetype ==# 'python'
    let cmd = 'python3 ' . f . a
  elseif &filetype ==# 'c'
    let cmd = 'cc -Wall -Wextra -Werror ' . f . ' -o /tmp/vim_run.out && /tmp/vim_run.out' . a
  elseif &filetype ==# 'go'
    " go run sur le package du fichier (tous ses fichiers, pas un seul)
    let cmd = 'cd ' . shellescape(expand('%:p:h'), 1) . ' && go run .' . a
  elseif &filetype ==# 'make'
    let cmd = 'make -C ' . shellescape(expand('%:p:h'), 1) . a
  else
    echo 'Pas de commande de lancement pour « ' . &filetype . ' »'
    return
  endif
  execute '!' . cmd
endfunction
command! -nargs=* Run call s:Run(<q-args>)
nnoremap <silent> <leader>cr :Run<CR>

function! s:Make() abort
  if &filetype ==# 'go'
    call s:GoLint()
    return
  endif
  silent! update
  let old = &l:makeprg
  if &filetype ==# 'c' && filereadable('Makefile')
    setlocal makeprg=make
  endif
  silent make!
  let &l:makeprg = old
  redraw!
  call s:ResumeQuickfix('lint')
endfunction
command! Lint call s:Make()
nnoremap <silent> <leader>cm :call <SID>Make()<CR>

function! s:Norminette() abort
  if !executable('norminette')
    echohl WarningMsg | echo 'norminette introuvable' | echohl None
    return
  endif
  silent! update
  execute '!norminette ' . shellescape(expand('%:p'), 1)
endfunction
command! Norm call s:Norminette()
nnoremap <silent> <leader>cn :Norm<CR>

function! s:TrimTrailing() abort
  let view = winsaveview()
  keeppatterns silent %substitute/\s\+$//e
  call winrestview(view)
endfunction
command! Trim call s:TrimTrailing()
nnoremap <silent> <leader>cw :call <SID>TrimTrailing()<CR>

" --------------------------------------------------------------
" 13. Revue de code : fichiers modifiés, diff contre git
" --------------------------------------------------------------
function! s:GitLines(args) abort
  if !executable('git')
    return []
  endif
  let out = systemlist('git -c core.quotepath=off ' . a:args)
  return v:shell_error ? [] : out
endfunction

function! s:GitRefs(A, L, P) abort
  return join(s:GitLines("for-each-ref --format='%(refname:short)' refs/heads refs/remotes refs/tags"), "\n")
endfunction

function! s:IsTextFile(f) abort
  return filereadable(a:f) && getfsize(a:f) < 1000000
        \ && a:f !~? '\.\(png\|jpe\?g\|gif\|ico\|webp\|pdf\|zip\|tar\|gz\|bz2\|xz\|7z\|o\|a\|so\|bin\|exe\|pyc\|woff2\?\|ttf\|otf\|mp[34]\|mov\|class\|jar\)$'
endfunction

function! s:OpenFiles(files) abort
  let files = filter(copy(a:files), {_, f -> s:IsTextFile(f)})
  if empty(files)
    echohl WarningMsg | echo 'Aucun fichier à ouvrir' | echohl None
    return
  endif
  if len(files) > 50
        \ && confirm(len(files) . ' fichiers, tous les ouvrir ?', "&Oui\n&Non", 2) != 1
    return
  endif
  for f in files[1:]
    execute 'badd ' . fnameescape(f)
  endfor
  execute 'edit ' . fnameescape(files[0])
  echo len(files) . ' fichiers ouverts : H / L pour naviguer, Espace+1..9 pour sauter'
endfunction

function! s:OpenAll(...) abort
  let files = []
  if a:0 == 0
    let files = s:GitLines('ls-files')
    if empty(files)
      let files = filter(glob('**/*', 0, 1), '!isdirectory(v:val)')
    endif
  else
    for pat in a:000
      call extend(files, glob(pat, 0, 1))
    endfor
  endif
  call s:OpenFiles(files)
endfunction
command! -nargs=* -complete=file OpenAll call s:OpenAll(<f-args>)

function! s:OpenChanged(...) abort
  let base = a:0 && !empty(a:1) ? a:1 : 'HEAD'
  let root = get(s:GitLines('rev-parse --show-toplevel'), 0, '')
  if empty(root)
    echohl ErrorMsg | echo 'Pas un dépôt git' | echohl None
    return
  endif
  let range = base ==# 'HEAD' ? 'HEAD' : base . '...HEAD'
  let files = []
  let items = []
  for line in s:GitLines('diff --name-status --diff-filter=d ' . shellescape(range))
    let f = split(line, "\t")
    let path = fnamemodify(root . '/' . f[-1], ':.')
    call add(files, path)
    call add(items, {'filename': path, 'lnum': 1, 'text': f[0]})
  endfor
  if base ==# 'HEAD'
    for u in s:GitLines('ls-files --others --exclude-standard')
      call add(files, u)
      call add(items, {'filename': u, 'lnum': 1, 'text': '?'})
    endfor
  endif
  call setqflist([], ' ', {'title': 'Modifié vs ' . base, 'items': items})
  call s:OpenFiles(files)
endfunction
command! -nargs=? -complete=custom,s:GitRefs OpenChanged call s:OpenChanged(<q-args>)

function! s:DiffEnd() abort
  for w in reverse(range(1, winnr('$')))
    if getbufvar(winbufnr(w), 'diff_base', 0)
      execute w . 'wincmd c'
    endif
  endfor
  diffoff!
endfunction

function! s:DiffBase(...) abort
  let ref = a:0 && !empty(a:1) ? a:1 : 'HEAD'
  if expand('%') ==# ''
    echo 'Buffer sans nom'
    return
  endif
  call s:DiffEnd()
  let rel = fnamemodify(expand('%:p'), ':.')
  let lines = systemlist('git show ' . shellescape(ref . ':./' . rel))
  if v:shell_error
    echohl ErrorMsg
    echo 'git show a échoué : fichier non suivi dans ' . ref . ' ?'
    echohl None
    return
  endif
  let ft = &filetype
  diffthis
  leftabove vnew
  setlocal buftype=nofile bufhidden=wipe noswapfile nobuflisted
  call setline(1, lines)
  let &l:filetype = ft
  let b:diff_base = 1
  execute 'file ' . fnameescape('[' . ref . '] ' . rel)
  setlocal nomodifiable
  diffthis
  wincmd p
endfunction
command! -nargs=? -complete=custom,s:GitRefs DiffBase call s:DiffBase(<q-args>)
command! DiffEnd call s:DiffEnd()

nnoremap <silent> <leader>oa :OpenAll<CR>
nnoremap <silent> <leader>oc :OpenChanged<CR>
nnoremap <leader>ob :OpenChanged<Space>
nnoremap <silent> <leader>od :DiffBase<CR>
nnoremap <leader>oD :DiffBase<Space>
nnoremap <silent> <leader>oq :DiffEnd<CR>

function! s:YankPath(with_line) abort
  let p = expand('%:.') . (a:with_line ? ':' . line('.') : '')
  call setreg(has('clipboard') ? '+' : '"', p)
  echo 'Copié : ' . p
endfunction
nnoremap <silent> <leader>yp :call <SID>YankPath(0)<CR>
nnoremap <silent> <leader>yl :call <SID>YankPath(1)<CR>

" --------------------------------------------------------------
" 14. Bascules (Espace + u + lettre) et aide
" --------------------------------------------------------------
nnoremap <silent> <leader>un :setlocal relativenumber!<CR>
nnoremap <silent> <leader>uw :setlocal wrap!<CR>
nnoremap <silent> <leader>us :setlocal spell!<CR>
nnoremap <silent> <leader>ul :setlocal list!<CR>
nnoremap <silent> <leader>? :SynGroup<CR>

" :Aide (ou Espace+H) : les raccourcis principaux dans une bulle
let s:aide = [
      \ 'Buffers    H / L   Espace+1..9   Espace+Espace dernier   Espace+x / X fermer',
      \ 'Onglets    Espace+tn nouveau  tc fermer  to buffer en onglet  th / tl  tH / tL déplacer',
      \ 'Fenêtres   Ctrl+hjkl   Espace+- / Espace+| split   Espace+z zoom   Espace+= égaliser',
      \ 'Terminal   Espace+T ouvrir/fermer   Espace+tv vertical   Espace+tt onglet   Échap Échap',
      \ 'Find       Espace+ff  fs (split)  fv (vertical)  ft (onglet)  fr récents',
      \ 'Grep       Espace+g motif / sélection   Espace+G mot   ]q [q   Espace+co / cc',
      \ 'Code       Espace+/ commenter  cf formater  cr lancer  cm linter  cw espaces',
      \ 'Go         Espace+cb build  ct tests  cT tests du package  K doc  iferr  Espace+uf',
      \ 'Git        Espace+oc modifiés  ob vs branche  od diff  oq fin diff  yl chemin:ligne',
      \ 'Divers     Espace+e explorateur  Espace+s remplacer  Espace+? groupe de syntaxe',
      \ ]

" Ferme la bulle à la première vraie touche (ignore les codes du terminal)
function! s:AideFiltre(id, key) abort
  if a:key[0] ==# "\x80"
    return 0
  endif
  call popup_close(a:id)
  return 1
endfunction

function! s:Aide() abort
  if exists('*popup_create')
    call popup_create(s:aide, {'title': ' Raccourcis (une touche pour fermer) ',
          \ 'pos': 'center', 'border': [], 'padding': [0, 1, 0, 1],
          \ 'borderchars': ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
          \ 'highlight': 'Pmenu', 'borderhighlight': ['PopupBorder'],
          \ 'mapping': 0, 'filter': function('s:AideFiltre')})
  else
    echo join(s:aide, "\n")
  endif
endfunction
command! Aide call s:Aide()
nnoremap <silent> <leader>H :Aide<CR>

" --------------------------------------------------------------
" 15. Réglages locaux (propres à la machine, hors dépôt)
" --------------------------------------------------------------
if filereadable(expand('~/.vimrc.local'))
  source ~/.vimrc.local
endif
