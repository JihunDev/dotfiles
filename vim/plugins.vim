" Vim plugins, managed by vim-plug (https://github.com/junegunn/vim-plug).
" Add a Plug line, then run `vim +PlugInstall` (or `script/install vim`). `dot` runs :PlugUpdate.

call plug#begin('~/.vim/plugged')

Plug 'morhetz/gruvbox'                 " colour scheme
Plug 'itchyny/lightline.vim'           " status line
Plug 'tpope/vim-sensible'              " defaults everyone agrees on
Plug 'tpope/vim-surround'              " cs"' changes surrounding quotes, ysiw) wraps a word
Plug 'tpope/vim-repeat'                " . repeats plugin actions
Plug 'tpope/vim-fugitive'              " :Git
Plug 'airblade/vim-gitgutter'          " git change markers in the sign column
Plug 'junegunn/fzf.vim'                " fuzzy finder (fzf itself comes from Homebrew)

call plug#end()

" ── Plugin settings ───────────────────────────────────────────────────────────
let g:lightline = { 'colorscheme': 'gruvbox' }
set noshowmode            " lightline already shows the mode

" fzf binary from Homebrew
if isdirectory('/opt/homebrew/opt/fzf')
  set rtp+=/opt/homebrew/opt/fzf
endif
nnoremap <leader>f :Files<CR>
nnoremap <leader>b :Buffers<CR>
nnoremap <leader>/ :Rg<CR>
nnoremap <leader>g :Git<CR>
