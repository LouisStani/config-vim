" ==============================================================
"  conf/signes.vim : signes git dans la marge
" ==============================================================

" Fonctions : autoload/maconf/signes.vim

" Par rapport au dernier commit (HEAD) : ▎ vert ligne ajoutée, ▎ jaune
" ligne modifiée, ▁ rouge lignes supprimées juste en dessous (▔ : au
" début du fichier). Recalculés à chaque modification du texte ; la
" version de HEAD est relue à l'ouverture, à l'enregistrement, en
" revenant dans le buffer ou dans Vim, et après une commande :!.
" Espace+ug les cache ou les remet (voir conf/bascules.vim).
let g:maconf_signes_git = 1
augroup maconf_signes_git
  autocmd!
  autocmd BufReadPost,BufWritePost,BufEnter,FocusGained,ShellCmdPost *
        \ call maconf#signes#maj(bufnr('%'), 1)
  autocmd TextChanged,InsertLeave * call maconf#signes#maj(bufnr('%'), 0)
augroup END

" ]h / [h : changement suivant / précédent
nnoremap <silent> ]h :call maconf#signes#suivant(1)<CR>
nnoremap <silent> [h :call maconf#signes#suivant(-1)<CR>
