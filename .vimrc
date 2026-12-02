" ==============================================================
"  .vimrc : Python / C / C++ / Markdown / Makefile
"  Vim 9.1+ · aucun plugin requis · <leader> = Espace
"  Palette de couleurs : dictionnaire s:c (section 2)
" ==============================================================

" --------------------------------------------------------------
" 1. Base
" --------------------------------------------------------------
set nocompatible
set encoding=utf-8
scriptencoding utf-8
set fileencoding=utf-8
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
set timeoutlen=500 ttimeoutlen=10 " plus de latence sur Echap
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
set completeopt=menuone,noselect
set complete-=i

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
silent! set fillchars+=eob:\ 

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

" Options de syntaxe intégrées
let g:python_highlight_all = 1
let g:python_indent = {
      \ 'open_paren': 'shiftwidth()',
      \ 'nested_paren': 'shiftwidth()',
      \ 'continue': 'shiftwidth()',
      \ 'closed_paren_align_last_line': v:false,
      \ }
let g:c_syntax_for_h = 1        " les .h sont du C, pas du C++
let c_space_errors = 1          " espaces de fin de ligne en rouge (norminette)
let c_no_curly_error = 1
let g:markdown_fenced_languages = ['python', 'c', 'cpp', 'sh', 'bash=sh', 'make', 'vim']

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
      \   'cOperator', 'cIncludeKw', 'cppStatement', 'cppAccess', 'cppModifier',
      \   'cppExceptions', 'cppStructure', 'cppCast', 'cppOperator',
      \   'makeStatement', 'makeSpecTarget', 'makePreCondit', 'makeDefine',
      \ ],
      \ 'XFunction': [
      \   'Function',
      \   'pythonFunction', 'pythonFunctionCall', 'pythonBuiltin', 'pythonBuiltinFunc',
      \   'pythonDecorator', 'pythonDecoratorName', 'pyCall',
      \   'cCustomFunc', 'cppSTLfunction', 'makeTarget', 'gitcommitSummary',
      \   'markdownLinkText',
      \ ],
      \ 'XVariable': [
      \   'Identifier',
      \   'pyVariable', 'pythonAttr', 'cVariable', 'makeIdent', 'netrwPlain',
      \ ],
      \ 'XClass': [
      \   'Type',
      \   'pythonBuiltinObj', 'pythonExceptions', 'pythonExClass', 'pythonClass',
      \   'pyClassName', 'pyClassBase', 'pyClassUse', 'pyBuiltinType',
      \   'cUserType', 'cStructName', 'cppClassName', 'cppBase', 'cppCamel',
      \   'cppNamespaceQual', 'cppSTLtype', 'cppSTLnamespace', 'cppSTLexception',
      \   'cppSTLios', 'cppSTLiterator', 'cppType', 'gitcommitBranch',
      \ ],
      \ 'XString': [
      \   'String', 'Character',
      \   'pythonString', 'pythonRawString', 'pythonFString', 'pythonRawFString',
      \   'pythonBytes', 'pythonRawBytes', 'pythonQuotes', 'pythonTripleQuotes',
      \   'pythonDocstring', 'cIncluded', 'cIncludePath', 'makeString',
      \   'markdownCode', 'markdownCodeBlock',
      \ ],
      \ 'XLiteral': [
      \   'Number', 'Float', 'Boolean', 'Constant',
      \   'pythonNumber', 'pythonFloat', 'pythonHexNumber', 'pythonOctNumber',
      \   'pythonBinNumber', 'pythonBoolean', 'pythonNone', 'pyBool', 'pyConstant',
      \   'cMacroConst', 'cppBoolean', 'markdownListMarker', 'markdownOrderedListMarker',
      \ ],
      \ 'XComment': [
      \   'Comment', 'SpecialComment',
      \   'pythonComment', 'pythonDoctest', 'pythonDoctestValue',
      \   'gitcommitComment', 'markdownCodeDelimiter', 'markdownBlockquote',
      \   'markdownRule', 'markdownHeadingRule', 'mdTableRule',
      \ ],
      \ 'XOperator': [
      \   'Operator', 'Delimiter', 'pyOperator', 'cOpSym', 'mdPipe',
      \ ],
      \ 'XSelf': [
      \   'pySelf', 'pythonClassVar', 'cppSelf',
      \ ],
      \ 'XSpecial': [
      \   'Special', 'SpecialChar', 'Tag', 'Debug',
      \   'pythonEscape', 'pythonStrFormat', 'pythonStrFormatting',
      \   'pythonStrTemplate', 'pyDunder', 'markdownEscape',
      \ ],
      \ 'XNormal': [
      \   'makeCommands',
      \ ],
      \ 'XH1': ['markdownH1', 'markdownH1Delimiter'],
      \ 'XH2': ['markdownH2', 'markdownH2Delimiter'],
      \ 'XH3': ['markdownH3', 'markdownH3Delimiter'],
      \ 'XH4': ['markdownH4', 'markdownH4Delimiter'],
      \ 'XH5': ['markdownH5', 'markdownH5Delimiter'],
      \ 'XH6': ['markdownH6', 'markdownH6Delimiter'],
      \ 'XBold': ['markdownBold', 'markdownBoldItalic'],
      \ 'XItalic': ['markdownItalic'],
      \ 'XLink': ['markdownUrl'],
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
  call s:Hi('XH1',       c.violet, 'NONE', 'bold')
  call s:Hi('XH2',       c.sky,    'NONE', 'bold')
  call s:Hi('XH3',       c.yellow, 'NONE', 'bold')
  call s:Hi('XH4',       c.green,  'NONE', 'bold')
  call s:Hi('XH5',       c.orange, 'NONE', 'bold')
  call s:Hi('XH6',       c.pink,   'NONE', 'bold')
  call s:Hi('XBold',     c.fg,     'NONE', 'bold')
  call s:Hi('XItalic',   c.fg,     'NONE', 'italic')
  call s:Hi('XLink',     c.sky,    'NONE', 'underline')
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
  call s:Hi('StlMode',      c.bg,      c.violet, 'bold')
  call s:Hi('StlPos',       c.bg,      c.sky,    'bold')
  call s:Hi('StlWarn',      c.bg,      c.red,    'bold')
  call s:Hi('TabLine',      c.fg2,     c.bg2)
  call s:Hi('TabLineSel',   c.bg,      c.sky,    'bold')
  call s:Hi('TabLineFill',  c.dim,     c.bg1)
  call s:Hi('Visual',       'NONE',    c.sel)
  call s:Hi('Search',       c.bg,      c.yellow)
  call s:Hi('IncSearch',    c.bg,      c.orange, 'bold')
  call s:Hi('CurSearch',    c.bg,      c.orange, 'bold')
  call s:Hi('MatchParen',   c.pink,    '#3a2450', 'bold')
  call s:Hi('Pmenu',        c.fg,      '#15151f')
  call s:Hi('PmenuSel',     c.bg,      c.sky,    'bold')
  call s:Hi('PmenuSbar',    'NONE',    c.bg2)
  call s:Hi('PmenuThumb',   'NONE',    c.dim)
  call s:Hi('WildMenu',     c.bg,      c.yellow, 'bold')
  call s:Hi('QuickFixLine', 'NONE',    c.sel)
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

  " --- Diff (code review) ---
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
" 3. Syntaxe enrichie (Python / C / C++ / Markdown)
" --------------------------------------------------------------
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

function! s:CSyntax(cpp) abort
  syntax match cVariable    +\<\h\w*\>\%(['"]\)\@!+
  syntax match cMacroConst  +\<_*\u[A-Z0-9_]\+\>\%(['"]\)\@!+
  syntax match cCustomFunc  +\<\h\w*\>\ze\s*(+
  syntax match cUserType    +\<[tseu]_\w\+\>+
  syntax match cStructName  +\<\%(struct\|union\|enum\)\s\+\zs\h\w*+
  syntax match cOpSym       "[-+*%=<>!&^~\x7c]\+"
  syntax match cIncludeKw   +^\s*\zs\%(#\|%:\)\s*include\>+
  syntax match cIncludePath +\%(include\s*\)\@<=[<"][^>"]*[>"]+
  if a:cpp
    syntax match cppClassName      +\<\%(class\|struct\)\s\+\zs\h\w*+
    syntax match cppBase           +\%(\<\%(public\|protected\|private\)\s\+\%(virtual\s\+\)\=\)\@40<=\h\w*+
    syntax match cppCamel          +\<_*\u\w*\l\w*\>\%(['"]\)\@!+
    syntax match cppNamespaceQual  +\<\h\w*\ze::+
    syntax keyword cppSelf this
  endif
endfunction

function! s:MarkdownSyntax() abort
  syntax match mdTableRule "^\s*[\x7c]\=\s*:\=-\+:\=\s*\%([\x7c]\s*:\=-\+:\=\s*\)\+[\x7c]\=\s*$"
  syntax match mdPipe      "[\x7c]"
endfunction

augroup syntax_extras
  autocmd!
  autocmd Syntax python   call s:PythonSyntax()
  autocmd Syntax c        call s:CSyntax(0)
  autocmd Syntax cpp      call s:CSyntax(1)
  autocmd Syntax markdown call s:MarkdownSyntax()
augroup END

function! s:SynStack() abort
  let ids = synstack(line('.'), col('.'))
  let names = empty(ids) ? 'aucun groupe' : join(map(copy(ids), 'synIDattr(v:val, "name")'), ' > ')
  let final = synIDattr(synIDtrans(synID(line('.'), col('.'), 1)), 'name')
  echo names . '  →  ' . final
endfunction
command! SynGroup call s:SynStack()

" --------------------------------------------------------------
" 4. Réglages par type de fichier
" --------------------------------------------------------------
function! s:SetupMakeprg() abort
  if &filetype ==# 'python'
    if executable('flake8')
      setlocal makeprg=flake8\ %:S
    elseif executable('ruff')
      setlocal makeprg=ruff\ check\ --output-format=concise\ %:S
    endif
    setlocal errorformat=%f:%l:%c:\ %m
  elseif &filetype ==# 'c'
    setlocal makeprg=cc\ -Wall\ -Wextra\ -Werror\ -fsyntax-only\ %:S
  elseif &filetype ==# 'cpp'
    setlocal makeprg=c++\ -std=c++17\ -Wall\ -Wextra\ -fsyntax-only\ %:S
  endif
endfunction

augroup filetype_settings
  autocmd!
  autocmd FileType * setlocal formatoptions-=o
  autocmd FileType python
        \ setlocal expandtab tabstop=4 shiftwidth=4 softtabstop=4
        \ colorcolumn=80 foldmethod=indent foldnestmax=3 |
        \ call s:SetupMakeprg()
  autocmd FileType c
        \ setlocal noexpandtab tabstop=4 shiftwidth=4 softtabstop=0
        \ cindent cinoptions=:0,l1,g0,t0,(0,W4
        \ colorcolumn=81 commentstring=/*\ %s\ */ |
        \ call s:SetupMakeprg()
  autocmd FileType cpp
        \ setlocal expandtab tabstop=4 shiftwidth=4 softtabstop=4
        \ cindent cinoptions=:0,l1,g0,t0,(0,W4
        \ colorcolumn=81 commentstring=//\ %s |
        \ call s:SetupMakeprg()
  autocmd FileType make setlocal noexpandtab tabstop=8 shiftwidth=8 softtabstop=0
  autocmd FileType markdown
        \ setlocal spell wrap linebreak tabstop=2 shiftwidth=2 softtabstop=2
  autocmd FileType gitcommit
        \ setlocal spell textwidth=72 colorcolumn=51,73
augroup END

augroup active_cursorline
  autocmd!
  autocmd WinEnter,BufEnter * setlocal cursorline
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
" 5. Barre de statut (couleur selon le mode)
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

function! StatusLine() abort
  if g:statusline_winid != win_getid()
    return ' %f %m%=%l:%c '
  endif
  let left = '%#StlMode# %{StlMode()} %#StatusLine# %f %m%r%h%w'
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
" 6. Mappings de base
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
" 7. Buffers & Onglets
" --------------------------------------------------------------
set showtabline=2

function! s:BufferLabel(buf, tails) abort
  if empty(a:buf.name)
    return '[No Name]'
  endif
  let tail = fnamemodify(a:buf.name, ':t')
  if count(a:tails, tail) > 1
    return fnamemodify(a:buf.name, ':~:.')
  endif
  return tail
endfunction

function! s:VisibleRange(widths, current) abort
  let first = a:current
  let last = a:current
  let used = a:widths[a:current]
  let grew = 1
  while grew
    let grew = 0
    if last + 1 < len(a:widths) && used + a:widths[last + 1] <= &columns
      let last += 1
      let used += a:widths[last]
      let grew = 1
    endif
    if first > 0 && used + a:widths[first - 1] <= &columns
      let first -= 1
      let used += a:widths[first]
      let grew = 1
    endif
  endwhile
  return [first, last]
endfunction

function! BufferTabline() abort
  let buffers = getbufinfo({'buflisted': 1})
  if empty(buffers)
    return ''
  endif
  let tails = map(copy(buffers), 'fnamemodify(v:val.name, ":t")')
  let labels = []
  for i in range(len(buffers))
    call add(labels, ' ' . (i + 1) . ':' . s:BufferLabel(buffers[i], tails)
          \ . (buffers[i].changed ? ' +' : '') . ' ')
  endfor
  let current = max([0, index(map(copy(buffers), 'v:val.bufnr'), bufnr('%'))])
  let [first, last] = s:VisibleRange(map(copy(labels), 'strwidth(v:val)'), current)
  let line = ''
  for i in range(first, last)
    let line .= buffers[i].bufnr == bufnr('%') ? '%#TabLineSel#' : '%#TabLine#'
    let line .= substitute(labels[i], '%', '%%', 'g')
  endfor
  return line . '%#TabLineFill#'
endfunction
set tabline=%!BufferTabline()

nnoremap <silent> L :bnext<CR>
nnoremap <silent> H :bprevious<CR>
nnoremap <silent> ]b :bnext<CR>
nnoremap <silent> [b :bprevious<CR>

nnoremap <silent> <leader>tn :tabnew<CR>
nnoremap <silent> <leader>tc :tabclose<CR>
nnoremap <silent> ]t :tabnext<CR>
nnoremap <silent> [t :tabprevious<CR>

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

" --------------------------------------------------------------
" 8. Fenêtres, terminal, explorateur
" --------------------------------------------------------------
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap <silent> <C-Up>    :resize +2<CR>
nnoremap <silent> <C-Down>  :resize -2<CR>
nnoremap <silent> <C-Left>  :vertical resize -2<CR>
nnoremap <silent> <C-Right> :vertical resize +2<CR>

nnoremap <silent> <leader>t :botright terminal ++rows=12<CR>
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

" --------------------------------------------------------------
" 9. Recherche de fichiers (:find flou) et de texte (:grep)
" --------------------------------------------------------------
set path+=**
set wildignore+=*/node_modules/*,*/.git/*,*/venv/*,*.o,*.pyc
nnoremap <leader>f :find<Space>
if exists('+findfunc')
  let s:project_files = []
  let s:find_max_depth = 4
  function! s:ListProjectFiles() abort
    if executable('rg')
      let cmd = 'rg --files --hidden --max-depth ' . s:find_max_depth
      for pat in ['!.git', '!node_modules', '!venv', '!*.o', '!*.pyc']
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
    return filter(files, '!isdirectory(v:val)')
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
    if getcmdline() !~# '^\s*fin\%[d]\s'
      return
    endif
    let &wildmode = s:find_wildmode
    if exists('*wildtrigger')
      call wildtrigger()
    endif
  endfunction
  set findfunc=s:FuzzyFind
  set wildoptions+=pum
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
  set grepprg=grep\ -rnIHE\ --exclude-dir=.git\ --exclude-dir=node_modules\ --exclude-dir=venv\ $*\ .
endif
nnoremap <leader>g :silent grep<Space>
nnoremap <leader>G :silent grep <C-r><C-w><CR>
command! Todo execute 'silent grep ' . escape(shellescape('TODO|FIXME|XXX|HACK'), '|')

augroup quickfix_auto
  autocmd!
  autocmd QuickFixCmdPost [^l]* cwindow | redraw!
  autocmd QuickFixCmdPost l* lwindow | redraw!
augroup END
nnoremap <silent> ]q :cnext<CR>
nnoremap <silent> [q :cprevious<CR>
nnoremap <silent> <leader>co :copen<CR>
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
" 10. Code : commenter, formater, lancer, linter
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
    endif
  elseif &filetype ==# 'cpp'
    if executable('clang-format')
      let name = empty(expand('%:t')) ? 'a.cpp' : expand('%:t')
      let cmd = 'clang-format --assume-filename=' . shellescape(name)
    endif
  endif
  if empty(cmd)
    echohl WarningMsg
    echo 'Aucun formateur pour « ' . &filetype . ' » (voir README)'
    echohl None
    return
  endif
  let before = getline(1, '$')
  let out = systemlist(cmd, before)
  if v:shell_error
    echohl ErrorMsg | echo 'Formateur en erreur : ' . get(out, 0, '') | echohl None
    return
  endif
  if out ==# before
    echo 'Déjà formaté'
    return
  endif
  let view = winsaveview()
  call setline(1, out)
  if line('$') > len(out)
    silent execute (len(out) + 1) . ',$delete _'
  endif
  call winrestview(view)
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
  elseif &filetype ==# 'cpp'
    let cmd = 'c++ -std=c++17 -Wall -Wextra -Werror ' . f . ' -o /tmp/vim_run.out && /tmp/vim_run.out' . a
  elseif &filetype ==# 'sh'
    let cmd = 'bash ' . f . a
  else
    echo 'Pas de commande de lancement pour « ' . &filetype . ' »'
    return
  endif
  execute '!' . cmd
endfunction
command! -nargs=* Run call s:Run(<q-args>)
nnoremap <silent> <leader>cr :Run<CR>

function! s:Make() abort
  silent! update
  let old = &l:makeprg
  if &filetype =~# '^c\(pp\)\=$' && filereadable('Makefile')
    setlocal makeprg=make
  endif
  silent make
  let &l:makeprg = old
  redraw!
  let n = len(filter(getqflist(), 'v:val.valid'))
  echo n ? n . ' problème(s), voir la liste (]q / [q)' : '✔ aucun problème'
endfunction
command! Lint call s:Make()
nnoremap <silent> <leader>cm :call <SID>Make()<CR>

command! Norm !norminette %
nnoremap <leader>cn :!norminette %<CR>

function! s:TrimTrailing() abort
  let view = winsaveview()
  keeppatterns silent %substitute/\s\+$//e
  call winrestview(view)
endfunction
command! Trim call s:TrimTrailing()
nnoremap <silent> <leader>cw :call <SID>TrimTrailing()<CR>

" --------------------------------------------------------------
" 11. Code review : ouvrir plusieurs fichiers, diff contre git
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
command! -nargs=? -complete=custom,s:GitRefs OpnChanged call s:OpenChanged(<q-args>)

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
command! -nargs=? -complete=custom,s:GitRefs DiffBase call s:DiffBase(<q-as>)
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
nnoremap <silent> <leader>yp :call <SIDYankPath(0)<CR>
nnoremap <silent> <leader>yl :call <SID>YankPath(1)<CR>

" --------------------------------------------------------------
" 12. Bascules (Espace + u + lettre) et aide
" --------------------------------------------------------------
nnoremap <silent> <leader>un :setlocal relativenumber!<CR>
nnoremap <silent> <leader>uw :setlocal wrap!<CR>
nnoremap <silent> <leader>us :setlocal spell!<CR>
nnoremap <silent> <leader>ul :setlocal list!<CR>
nnoremap <silent> <leader>? :SynGroup<CR>

" --------------------------------------------------------------
" 13. Réglages locaux (machine-spécifiques, hors dépôt)
" --------------------------------------------------------------
if filereadable(expand('~/.vimrc.local'))
  source ~/.vimrc.local
endif
