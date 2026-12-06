" ==============================================================
"  vimrc : tronc commun (C / Python / Go / Makefile)
"  Vim 8.2 à 9.1 · aucun plugin · rien à installer
"  Réglages par langage : ~/.vim/after/ftplugin/<langage>.vim
"  Fonctions partagées  : ~/.vim/autoload/maconf.vim
"  <leader> = Espace · Espace+H affiche les raccourcis
" ==============================================================

" --------------------------------------------------------------
" 1. Base
" --------------------------------------------------------------
set nocompatible
set encoding=utf-8
scriptencoding utf-8
" La touche <leader> doit être choisie AVANT le premier mapping qui
" l'utilise (sinon ces mappings restent sur « \ »)
let mapleader = ' '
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
" Séquences du terminal (clics, focus) : ne jamais les voir s'afficher
set timeoutlen=500 ttimeoutlen=100

" 1. Souris : protocole SGR, que Vim reconnaît sans ambiguïté
if has('mouse_sgr')
  set ttymouse=sgr
endif

" 2. Focus : le terminal n'envoie plus rien quand tu changes de fenêtre
let &t_fe = ''
let &t_fd = ''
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

" Options lues par les fichiers de syntaxe livrés avec Vim (elles doivent
" exister avant l'ouverture du fichier, d'où leur place ici)
let g:python_highlight_all = 1
let g:python_indent = {
      \ 'open_paren': 'shiftwidth()',
      \ 'nested_paren': 'shiftwidth()',
      \ 'continue': 'shiftwidth()',
      \ 'closed_paren_align_last_line': v:false,
      \ }
let g:c_syntax_for_h = 1        " les .h sont du C
let g:python_recommended_style = 0  " l'indentation Python est réglée dans after/ftplugin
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
" let g:go_fmt_cmd = 'gofmt'                  " (dans ~/.vimrc.local) si goimports est lent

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
" 3. Commandes uniformes et paramètres cohérents
" --------------------------------------------------------------
" Les mêmes commandes dans tous les langages. Chaque fichier
" after/ftplugin/<langage>.vim les redéfinit en local au buffer
" (command! -buffer) ; ici, les versions par défaut affichent seulement
" un message pour les types de fichiers qui ne les ont pas.
command! Lint    call maconf#absent('Lint')
command! Format  call maconf#absent('Format')
command! Run     call maconf#absent('Run')
command! Build   call maconf#absent('Build')
command! Test    call maconf#absent('Test')
command! TestPkg call maconf#absent('TestPkg')

nnoremap <silent> <leader>cm :Lint<CR>
nnoremap <silent> <leader>cf :Format<CR>
nnoremap <silent> <leader>cr :Run<CR>
nnoremap <silent> <leader>cb :Build<CR>
nnoremap <silent> <leader>ct :Test<CR>
nnoremap <silent> <leader>cT :TestPkg<CR>

" Paramètres en bleu italique dans tout le corps des fonctions : le moteur
" est dans autoload/maconf.vim, chaque ftplugin fournit son analyseur
" (b:maconf_parametres). SafeState : Vim est au repos après n'importe
" quelle commande ; le cache sur b:changedtick rend l'appel gratuit.
augroup maconf_parametres
  autocmd!
  autocmd BufWinEnter,WinEnter,TextChanged,InsertLeave,FileType,BufWritePost,CursorHold *
        \ call maconf#parametres()
  if exists('##SafeState')
    autocmd SafeState * call maconf#parametres()
  endif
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
" 4. Barre d'état (couleur selon le mode, branche git)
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
" 5. Mappings de base
" --------------------------------------------------------------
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
" 6. Buffers et onglets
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

" Zones cliquables des buffers dans la barre du haut : [début, fin, bufnr]
" (colonnes d'écran, à partir de 1), recalculées à chaque affichage
let s:zones_buffers = []

function! BufferTabline() abort
  " onglets à droite : « 1 2 3 », l'onglet courant en violet. %NT rend
  " chaque numéro cliquable (Vim gère ce clic lui-même).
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

  let s:zones_buffers = []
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
  " un nom trop long pour la barre est coupé par la gauche : « <…fin »
  if strwidth(labels[current]) > largeur
    let labels[current] = ' <' . strcharpart(labels[current],
          \ strchars(labels[current]) - largeur + 2)
  endif
  let [first, last] = s:VisibleRange(map(copy(labels), 'strwidth(v:val)'),
        \ current, largeur)
  let line = ''
  let col = 1
  for i in range(first, last)
    let w = strwidth(labels[i])
    call add(s:zones_buffers, [col, col + w - 1, buffers[i].bufnr])
    let col += w
    let line .= buffers[i].bufnr == bufnr('%') ? '%#TabLineSel#' : '%#TabLine#'
    let line .= substitute(labels[i], '%', '%%', 'g')
  endfor
  return line . '%#TabLineFill#' . onglets
endfunction
set tabline=%!BufferTabline()

" Clic dans la barre du haut :
"   clic gauche sur un buffer   -> ce buffer s'affiche
"   clic milieu sur un buffer   -> ce buffer se ferme (s'il est enregistré)
"   clic sur un numéro d'onglet -> cet onglet (géré par Vim, via %NT)
" Ailleurs, la souris garde son comportement normal (sélection, etc.).
function! s:BufferSousSouris() abort
  let visible = &showtabline == 2 || (&showtabline == 1 && tabpagenr('$') > 1)
  if !exists('*getmousepos') || !visible
    return 0
  endif
  " la barre du haut occupe toujours la ligne 1 de l'écran
  let pos = getmousepos()
  if pos.screenrow != 1
    return 0
  endif
  for [debut, fin, buf] in s:zones_buffers
    if pos.screencol >= debut && pos.screencol <= fin
      return buf
    endif
  endfor
  return 0
endfunction

function! s:AllerAuBuffer(buf) abort
  " depuis un terminal ou la quickfix, on revient d'abord à une fenêtre normale
  if &buftype !=# ''
    for w in range(1, winnr('$'))
      if getbufvar(winbufnr(w), '&buftype') ==# ''
        execute w . 'wincmd w'
        break
      endif
    endfor
  endif
  execute 'buffer ' . a:buf
endfunction

function! s:FermerBuffer(buf) abort
  if getbufvar(a:buf, '&modified')
    call maconf#avertir('« ' . fnamemodify(bufname(a:buf), ':t')
          \ . ' » est modifié : enregistre-le avant de le fermer')
  elseif a:buf == bufnr('%')
    call s:CloseBuffer()
  else
    execute 'bdelete ' . a:buf
  endif
  redrawtabline
endfunction

function! s:ClicGauche() abort
  let buf = s:BufferSousSouris()
  return buf ? "\<Cmd>call " . s:nom_aller . '(' . buf . ")\<CR>" : "\<LeftMouse>"
endfunction

function! s:ClicMilieu() abort
  let buf = s:BufferSousSouris()
  return buf ? "\<Cmd>call " . s:nom_fermer . '(' . buf . ")\<CR>" : "\<MiddleMouse>"
endfunction

" nom complet (<SNR>N_…) des fonctions appelées depuis les clics
let s:nom_aller = get(function('s:AllerAuBuffer'), 'name')
let s:nom_fermer = get(function('s:FermerBuffer'), 'name')

" <Cmd> existe depuis Vim 8.2.1978 : avant, le clic reste celui de Vim
if has('patch-8.2.1978')
  for s:m in ['n', 'x', 'i']
    execute s:m . 'noremap <expr> <silent> <LeftMouse> <SID>ClicGauche()'
    execute s:m . 'noremap <expr> <silent> <MiddleMouse> <SID>ClicMilieu()'
  endfor
  unlet s:m
endif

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

" Onglets : Tab / Shift+Tab pour passer de l'un à l'autre, Espace+a…
" pour le reste (« a » comme « autre onglet »). Dans un terminal, Tab et
" Ctrl+I sont la même touche : le saut avant de la jumplist (Ctrl+I) passe
" donc sur Ctrl+N ; Ctrl+O reste le saut arrière.
nnoremap <silent> <Tab>   :tabnext<CR>
nnoremap <silent> <S-Tab> :tabprevious<CR>
nnoremap <C-n> <C-i>
nnoremap <silent> <leader>an :tabnew<CR>
nnoremap <silent> <leader>ac :tabclose<CR>
nnoremap <silent> <leader>ao :tabonly<CR>
nnoremap <silent> <leader>ab :tab split<CR>
nnoremap <silent> <leader>ah :silent! -tabmove<CR>
nnoremap <silent> <leader>al :silent! +tabmove<CR>
for i in range(1, 9)
  execute 'nnoremap <silent> <leader>a' . i . ' :silent! tabnext ' . i . '<CR>'
endfor

" --------------------------------------------------------------
" 7. Fenêtres, terminal, explorateur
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

" Terminal (fonctions dans autoload/maconf.vim)
"   Espace+t  ouvre / ferme toujours le même terminal en bas
"   Espace+T  nouveau terminal en split vertical
"   Espace+at nouveau terminal dans un onglet
nnoremap <silent> <leader>t :call maconf#basculer_terminal()<CR>
nnoremap <silent> <leader>T :call maconf#terminal('vertical', maconf#dossier())<CR>
nnoremap <silent> <leader>at :call maconf#terminal('onglet', maconf#dossier())<CR>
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
" 8. Find (fichiers) et grep (texte)
" --------------------------------------------------------------
set path=.,**
set wildignore+=*/node_modules/*,*/.git/*,*/venv/*,*/.venv/*,*/__pycache__/*
set wildignore+=*.o,*.a,*.so,*.pyc,*/bin/*,coverage.*

" Espace+f trouver · Espace+S en split · Espace+V en split vertical ·
" Espace+F dans un onglet · Espace+r fichiers récents
nnoremap <leader>f :find<Space>
nnoremap <leader>S :sfind<Space>
nnoremap <leader>V :vertical sfind<Space>
nnoremap <leader>F :tabfind<Space>
nnoremap <silent> <leader>r :call <SID>Recents()<CR>

" Fichiers récents (v:oldfiles) : choisir un numéro
function! s:Recents() abort
  let fichiers = filter(copy(v:oldfiles),
        \ 'filereadable(expand(v:val)) && v:val !~# "/\\.git/"')[:19]
  if empty(fichiers)
    call maconf#avertir('Aucun fichier récent')
    return
  endif
  let choix = inputlist(['Fichiers récents :']
        \ + map(copy(fichiers), '(v:key + 1) . ". " . fnamemodify(v:val, ":~:.")'))
  if choix >= 1 && choix <= len(fichiers)
    execute 'edit ' . fnameescape(expand(fichiers[choix - 1]))
  endif
endfunction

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
  call maconf#quickfix('grep « ' . a:texte . ' »')
endfunction
nnoremap <leader>g :silent grep!<Space>
nnoremap <silent> <leader>G :call <SID>Grep(expand('<cword>'), 'mot')<CR>
xnoremap <silent> <leader>g "zy:call <SID>Grep(@z, 'litteral')<CR>
command! Todo call s:Grep('TODO|FIXME|XXX|HACK', 'regex')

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
" 9. Édition : commenter, espaces de fin, souris et copier-coller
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

function! s:TrimTrailing() abort
  let view = winsaveview()
  keeppatterns silent %substitute/\s\+$//e
  call winrestview(view)
endfunction
command! Trim call s:TrimTrailing()
nnoremap <silent> <leader>cw :call <SID>TrimTrailing()<CR>

" --- Souris et presse-papiers ---
" Sélectionner à la souris (glisser, double-clic = un mot, triple-clic =
" une ligne), puis :
"   Ctrl+C  copier la sélection        (aussi Espace+y)
"   Ctrl+X  couper la sélection
"   Ctrl+V  coller, en mode normal, insertion, visuel ou commande
"           (aussi Espace+p)
" Le texte va dans le presse-papiers du système quand c'est possible :
" registre + si Vim a +clipboard, sinon wl-copy, xclip, xsel, pbcopy ou
" clip.exe, sinon la séquence OSC 52 (comprise par la plupart des
" terminaux récents). Il reste dans tous les cas dans le registre de Vim,
" donc Ctrl+V recolle toujours ce qui vient d'être copié.
" Ctrl+V servait au mode visuel bloc : il passe sur Ctrl+Q (déjà prévu
" par Vim pour ça), qui sert aussi à insérer un caractère spécial.
" Pour la sélection du terminal lui-même (sans Vim) : Shift + glisser.

" Commandes externes [copier, coller] selon le système ('' si absente)
function! s:OutilsPressePapiers() abort
  if exists('s:outils_pp')
    return s:outils_pp
  endif
  let s:outils_pp = ['', '']
  if !empty($WAYLAND_DISPLAY) && executable('wl-copy')
    let s:outils_pp = ['wl-copy', executable('wl-paste') ? 'wl-paste --no-newline' : '']
  elseif !empty($DISPLAY) && executable('xclip')
    let s:outils_pp = ['xclip -selection clipboard -in', 'xclip -selection clipboard -out']
  elseif !empty($DISPLAY) && executable('xsel')
    let s:outils_pp = ['xsel --clipboard --input', 'xsel --clipboard --output']
  elseif executable('pbcopy')
    let s:outils_pp = ['pbcopy', executable('pbpaste') ? 'pbpaste' : '']
  elseif executable('clip.exe')
    let s:outils_pp = ['clip.exe', '']
  endif
  return s:outils_pp
endfunction

" OSC 52 : le terminal place lui-même le texte dans le presse-papiers
function! s:Osc52(texte) abort
  if has('gui_running') || !exists('*echoraw') || strlen(a:texte) > 74994
    return 0
  endif
  if exists('*base64_encode') && exists('*str2blob')
    let b64 = base64_encode(str2blob([a:texte]))
  elseif executable('base64')
    let b64 = substitute(system('base64', a:texte), '\n', '', 'g')
  else
    return 0
  endif
  let seq = "\e]52;c;" . b64 . "\x07"
  if !empty($TMUX)
    let seq = "\ePtmux;\e" . seq . "\e\\"
  endif
  call echoraw(seq)
  return 1
endfunction

" Après une copie dans le registre " : l'envoie au presse-papiers système
function! s:VersSysteme() abort
  let texte = getreg('"')
  let nb = len(split(texte, "\n", 1)) - (texte =~# "\n$" ? 1 : 0)
  let ou = 'dans Vim seulement'
  if has('clipboard')
    call setreg('+', texte, getregtype('"'))
    let ou = 'presse-papiers'
  else
    let cmd = s:OutilsPressePapiers()[0]
    if !empty(cmd)
      call system(cmd, texte)
      if !v:shell_error
        let ou = 'presse-papiers'
      endif
    endif
    if ou !=# 'presse-papiers' && s:Osc52(texte)
      let ou = 'presse-papiers (OSC 52)'
    endif
  endif
  echo 'Copié : ' . nb . ' ligne(s), ' . ou
endfunction

" Avant de coller : nom du registre qui contient le presse-papiers
" système (il est d'abord recopié dans " s'il vient d'un outil externe)
function! s:RegistreColler() abort
  if has('clipboard')
    return '+'
  endif
  let cmd = s:OutilsPressePapiers()[1]
  if !empty(cmd)
    let texte = system(cmd)
    if !v:shell_error && !empty(texte) && texte !=# getreg('"')
      call setreg('"', texte, texte =~# "\n$" ? 'V' : 'v')
    endif
  endif
  return '"'
endfunction

xnoremap <silent> <C-c> y:<C-u>call <SID>VersSysteme()<CR>
xnoremap <silent> <leader>y y:<C-u>call <SID>VersSysteme()<CR>
xnoremap <silent> <C-x> d:<C-u>call <SID>VersSysteme()<CR>
nnoremap <expr> <silent> <C-v> '"' . <SID>RegistreColler() . 'P'
nnoremap <expr> <silent> <leader>p '"' . <SID>RegistreColler() . 'P'
" en visuel, le texte collé remplace la sélection sans écraser le registre
xnoremap <expr> <silent> <C-v> '"' . <SID>RegistreColler() . (has('patch-8.2.4242') ? 'P' : 'p')
xnoremap <expr> <silent> <leader>p '"' . <SID>RegistreColler() . (has('patch-8.2.4242') ? 'P' : 'p')
" en insertion, <C-g>u permet d'annuler le collage seul ; <C-r><C-o>
" colle le texte tel quel, sans réindentation
inoremap <expr> <C-v> "\<C-g>u\<C-r>\<C-o>" . <SID>RegistreColler()
cnoremap <expr> <C-v> "\<C-r>\<C-r>" . <SID>RegistreColler()
nnoremap <C-q> <C-v>
xnoremap <C-q> <C-v>

" --------------------------------------------------------------
" 10. Revue de code : fichiers modifiés, diff contre git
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
" 11. Bascules (Espace + u + lettre) et aide
" --------------------------------------------------------------
nnoremap <silent> <leader>un :setlocal relativenumber!<CR>
nnoremap <silent> <leader>uw :setlocal wrap!<CR>
nnoremap <silent> <leader>us :setlocal spell!<CR>
nnoremap <silent> <leader>ul :setlocal list!<CR>

" :SynGroup (Espace+?) : groupes de syntaxe sous le curseur, du plus
" général au plus précis, puis le groupe de couleur final
function! s:SynGroup() abort
  let pile = map(synstack(line('.'), col('.')), 'synIDattr(v:val, "name")')
  let final = synIDattr(synIDtrans(synID(line('.'), col('.'), 1)), 'name')
  echo empty(pile) ? 'Aucun groupe de syntaxe ici'
        \ : join(pile, ' > ') . '  →  ' . (empty(final) ? 'Normal' : final)
endfunction
command! SynGroup call s:SynGroup()
nnoremap <silent> <leader>? :SynGroup<CR>

" :Aide (ou Espace+H) : les raccourcis principaux dans une bulle
let s:aide = [
      \ 'Essentiel  Espace+f trouver   Espace+e explorateur   Espace+t terminal',
      \ 'Onglets    Tab / Shift+Tab   Espace+a1..9   an nouveau  ac fermer  ab buffer  ah / al',
      \ 'Buffers    H / L   Espace+1..9   Espace+Espace dernier   Espace+x / X fermer',
      \ 'Fenêtres   Ctrl+hjkl   Espace+- / Espace+| split   Espace+z zoom   Espace+= égaliser',
      \ 'Find       Espace+S split  V vertical  F onglet  r récents   Terminal : T vertical  at onglet',
      \ 'Grep       Espace+g motif / sélection   Espace+G mot   ]q [q   Espace+co / cc',
      \ 'Code       Espace+cm lint  cf format  cr run  cb build  ct test  cT tests du package',
      \ 'Go         K doc  Espace+cs test sous le curseur  ca fichier ↔ _test.go  iferr  uf',
      \ 'Édition    Espace+/ commenter   Espace+s remplacer   Espace+cw espaces   Ctrl+N saut avant',
      \ 'Souris     clic en haut : buffer / onglet  (milieu : fermer)   Ctrl+C copier  X couper  V coller',
      \ 'Git        Espace+oc modifiés  ob vs branche  od diff  oq fin  yl chemin:ligne  ? syntaxe',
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
" 12. Réglages locaux (propres à la machine, hors dépôt)
" --------------------------------------------------------------
if filereadable(expand('~/.vimrc.local'))
  source ~/.vimrc.local
endif
