
"--------------------------------------------------------------------------
" base setting

augroup MyAutoCmd
  autocmd!
augroup END

set noswapfile
set ruler
set cmdheight=2
set laststatus=2
set title
set showcmd

" indent
set autoindent
set tabstop=4
set shiftwidth=2
set softtabstop=-1  " shiftwidth と同じ幅にする
set smarttab
set expandtab

set clipboard=unnamed,autoselect

" Configuration file for vim
set modelines=0		" CVE-2007-2438

set backspace=indent,eol,start

" search
set ignorecase
set smartcase

" buffer / undo
set hidden
set undofile
let &undodir = expand('~/.vim/undo')
if !isdirectory(&undodir)
  call mkdir(&undodir, 'p')
endif

" gitgutter などの反映を早くする
set updatetime=300

" Don't write backup file if vim is being called by "crontab -e"
autocmd MyAutoCmd BufWrite /private/tmp/crontab.* set nowritebackup nobackup
" Don't write backup file if vim is being called by "chpass"
autocmd MyAutoCmd BufWrite /private/etc/pw.* set nowritebackup nobackup
set backupcopy=yes

set encoding=utf-8
set fileencodings=utf-8,euc-jp,sjis,cp932,iso-2022-jp
set fileformats=unix,dos,mac

"--------------------------------------------------------------------------
" base key map
let mapleader = "\<Space>"
inoremap jk <esc>
nnoremap ss :<C-u>update<CR>

" move cursol
" 表示行で移動する。カウント付き（5j など）は論理行で移動する
" オペレータ待機モードでは標準の j/k（行単位）のままにする
nnoremap <expr> j v:count ? 'j' : 'gj'
nnoremap <expr> k v:count ? 'k' : 'gk'
xnoremap <expr> j v:count ? 'j' : 'gj'
xnoremap <expr> k v:count ? 'k' : 'gk'
" オペレータ待機モードでも使う（dL で行末まで削除など）
" 選択モード（スニペットのプレースホルダ等）では文字入力にしたいので外す
noremap <S-h>   ^
noremap <S-j>   }
noremap <S-k>   {
noremap <S-l>   $
sunmap <S-h>
sunmap <S-j>
sunmap <S-k>
sunmap <S-l>

" not using
nnoremap ZZ <Nop>
nnoremap ZQ <Nop>
nnoremap Q <Nop>

" search,convert
nnoremap <silent> <Space><Space> "zyiw:let @/ = '\<' . @z . '\>'<CR>:set hlsearch<CR>
nnoremap <silent> <Leader>* "zyiw:let @/ =  @z <CR>:set hlsearch<CR>
nnoremap <silent> <Esc><Esc> <Cmd>nohlsearch<CR>
nmap # <Space><Space>:%s/<C-r>///g<Left><Left>

" search,convert
nnoremap Y y$
nnoremap <Leader>y :%y<CR>

" add empty line
inoremap <S-CR> <End><CR>
inoremap <C-S-CR> <Home><CR><Up>
nnoremap <S-CR> mzo<ESC>`z
nnoremap <C-S-CR> mzO<ESC>`z
nmap ✠ <S-CR>
imap ✠ <S-CR>
nmap ✢ <C-S-CR>
imap ✢ <C-S-CR>

"--------------------------------------------------------------------------
" operator-camelize

nmap <Leader>c <plug>(operator-camelize-toggle)
xmap <Leader>c <plug>(operator-camelize-toggle)

"--------------------------------------------------------------------------
"vimrc reedit setting
nnoremap <silent> <Leader>ve :<C-u>edit $MYVIMRC<CR>
nnoremap <silent> <Leader>vr :<C-u>source $MYVIMRC<CR>

if !has('gui_running') && !(has('win32') || has('win64'))
    " .vimrcの再読込時にも色が変化するようにする
    autocmd MyAutoCmd BufWritePost $MYVIMRC nested source $MYVIMRC
else
    " .vimrcの再読込時にも色が変化するようにする
    autocmd MyAutoCmd BufWritePost $MYVIMRC source $MYVIMRC |
                \if has('gui_running') | source $MYGVIMRC | endif
    autocmd MyAutoCmd BufWritePost $MYGVIMRC if has('gui_running') | source $MYGVIMRC | endif
endif

"--------------------------------------------------------------------------
"dein setting
let s:dein_dir = expand('~/.cache/dein')
let s:dein_repo_dir = s:dein_dir . '/repos/github.com/Shougo/dein.vim'

" install dein.vim if not exist
if &runtimepath !~# '/dein.vim'
  if !isdirectory(s:dein_repo_dir)
    execute '!git clone https://github.com/Shougo/dein.vim' s:dein_repo_dir
  endif
  execute 'set runtimepath^=' . fnamemodify(s:dein_repo_dir, ':p')
endif

" setting start
if dein#load_state(s:dein_dir)
  call dein#begin(s:dein_dir)

  " setting TOML files
  let g:rc_dir    = expand('~/.vim/rc')
  let s:toml      = g:rc_dir . '/dein.toml'
  let s:lazy_toml = g:rc_dir . '/dein_lazy.toml'

  " read TOML and cache
  call dein#load_toml(s:toml,      {'lazy': 0})
  call dein#load_toml(s:lazy_toml, {'lazy': 1})

  "setting finish
  call dein#end()
  call dein#save_state()
endif

" 不要になったプラグインの削除は必要な時だけ :DeinClean で行う
command! DeinClean call map(dein#check_clean(), "delete(v:val, 'rf')") | call dein#recache_runtimepath()

" プラグインの ftplugin / colorscheme を使うため、dein の読み込み後に設定する
filetype plugin indent on
syntax enable
colorscheme desert

" If you want to install not installed plugins on startup.
if dein#check_install()
  call dein#install()
endif

"--------------------------------------------------------------------------
"display setting

set number
set incsearch
set hlsearch
set showmatch

set list
set listchars=tab:»-,trail:-,extends:»,precedes:«,nbsp:%

" 全角スペースの可視化
function! s:highlight_zenkaku_space() abort
  if !exists('w:zenkaku_space_match')
    " 下の行の"　"は全角スペース
    let w:zenkaku_space_match = matchadd('ZenkakuSpace', '　')
  endif
endfunction
highlight ZenkakuSpace term=underline ctermbg=Blue guibg=darkgray gui=underline
autocmd MyAutoCmd ColorScheme * highlight ZenkakuSpace term=underline ctermbg=Blue guibg=darkgray gui=underline
autocmd MyAutoCmd VimEnter,WinEnter,WinNew * call s:highlight_zenkaku_space()

"Airline
set showtabline=2 " 常にタブラインを表示
let g:airline#extensions#tabline#enabled = 1
let g:airline#extensions#tabline#buffer_idx_mode = 1
let g:airline_theme='papercolor' "落ち着いた色調が好き
let g:airline_powerline_fonts = 1

"--------------------------------------------------------------------------
"ddu.vim

let s:win_border = 'rounded'
let s:win_height = '&lines - 3'
let s:win_width = '&columns / 2 - 3'
let s:win_col = 1
let s:win_row = 0
let s:preview_row = 3
let s:preview_col = '&columns / 2'

if dein#is_available('ddu.vim')
call ddu#custom#patch_global({
\	'ui': 'ff',
\	'uiParams': {
\		'ff': {
\			'ignoreEmpty': v:true,
\			'split': 'floating',
\			'startAutoAction': v:true,
\			'autoAction': { 'name': 'preview', 'delay': 0, },
\			'prompt': '> ',
\			'startFilter': v:true,
\			'filterSplitDirection': 'floating',
\			'filterFloatingPosition': 'top',
\			'floatingBorder': s:win_border,
\			'winHeight': s:win_height,
\			'winWidth': s:win_width,
\			'winRow': s:win_row,
\			'winCol': s:win_col,
\			'previewFloating': v:true,
\			'previewFloatingBorder': s:win_border,
\			'previewHeight': s:win_height,
\			'previewWidth': s:win_width,
\			'previewRow': s:preview_row,
\			'previewCol': s:preview_col,
\		},
\		'filer': {
\			'winWidth': 40,
\			'split': 'vertical',
\			'splitDirection': 'topleft',
\			'sort': 'filename',
\			'sortTreesFirst': v:true,
\		},
\	},
\	'sourceOptions': {
\		'_': {
\			'matchers': ['matcher_fzf'],
\			'sorters': ['sorter_fzf'],
\			'ignoreCase': v:true,
\		},
\		'file': {
\			'columns': ['icon_filename'],
\		},
\		'line': {
\			'sorters': [],
\		},
\	},
\	'filterParams': {
\		'matcher_fzf': {
\			'highlightMatched': 'Search',
\		},
\	},
\	'kindOptions': {
\		'file': {
\			'defaultAction': 'open',
\		},
\		'word': {
\			'defaultAction': 'append',
\		},
\	},
\	'actionOptions': {
\		'narrow': {
\			'quit': v:true,
\		},
\	},
\})

call ddu#custom#patch_local('file_rec', {
\	'sources': [{
\		'name':'file_rec',
\		'params': {
\			'ignoredDirectories': ['.git', 'var', 'node_modules', ]
\		},
\	}],
\})

call ddu#custom#patch_local('filer', {
\	'ui': 'filer',
\	'sources': [
\		{'name': 'file', 'params': {}},
\	],
\	'resume': v:true,
\ })

call ddu#custom#patch_local('grep', {
\	'sourceParams' : {
\		'rg' : {
\			'args': ['--column', '--no-heading', '--color', 'never', '-i'],
\		},
\	 },
\	'uiParams': {
\		'ff': {
\			'startFilter': v:false,
\		 }
\	 },
\	'resume': v:true,
\ })
endif

nnoremap <Leader>b <Cmd>Ddu buffer -ui-param-ff-startFilter=v:false<CR>
nnoremap <Leader>o <Cmd>Ddu line<CR>
nnoremap <Leader>" <Cmd>Ddu register -ui-param-ff-startFilter=v:false<CR>
nnoremap <Leader>e <Cmd>Ddu -name=file_rec<CR>
nnoremap <Leader>/ <Cmd>Ddu rg -name=grep -source-param-rg-input='`'Pattern: '->input('<cword>'->expand())`'<CR>
nnoremap <C-g> <Cmd>Ddu -name=grep<CR>
nnoremap <C-n> <Cmd>call ddu#ui#multi_actions(['cursorNext', 'itemAction'], 'grep')<CR>
nnoremap <C-p> <Cmd>call ddu#ui#multi_actions(['cursorPrevious', 'itemAction'], 'grep')<CR>

"--------------------
" FF
"--------------------
autocmd MyAutoCmd FileType ddu-ff call s:ddu_ff_settings()
function! s:ddu_ff_settings() abort
	nnoremap <buffer><silent> <CR> <Cmd>call ddu#ui#do_action('itemAction')<CR>
	nnoremap <buffer><silent> s <Cmd>call ddu#ui#do_action('toggleSelectItem')<CR>
	nnoremap <buffer><silent> i <Cmd>call ddu#ui#do_action('openFilterWindow')<CR>
	nnoremap <buffer><silent> q <Cmd>call ddu#ui#do_action('quit')<CR>
	nnoremap <buffer><silent> <C-g> <Cmd>call ddu#ui#do_action('quit')<CR>
endfunction
autocmd MyAutoCmd FileType ddu-ff-filter call s:ddu_filter_my_settings()
function! s:ddu_filter_my_settings() abort
	inoremap <buffer> <C-n> <Nop>
	inoremap <buffer> <C-p> <Nop>
	nnoremap <buffer> <CR> :q<CR>
	nnoremap <buffer> q :q<CR>
	inoremap <buffer> <CR> <ESC>:q<CR>
	inoremap <buffer> jj <ESC>:q<CR>
	inoremap <buffer> jk <ESC>:q<CR>
	inoremap <buffer> kj <ESC>:q<CR>
	inoremap <buffer> kk <ESC>:q<CR>
endfunction

"--------------------
" Filer
"--------------------

nnoremap <Leader>fi <Cmd>call ddu#start({
\   'name': 'filer',
\   'searchPath': expand('%:p'),
\ })<CR>

autocmd MyAutoCmd FileType ddu-filer call s:ddu_filer_my_settings()
function! s:ddu_filer_my_settings() abort

	nnoremap <buffer><silent> hd
	\ <Cmd>call ddu#ui#do_action('updateOptions', #{
	\   sourceOptions: #{
	\     _: #{
	\       matchers: ToggleHidden(),
	\     },
	\   },
	\ })<CR>
	\<Cmd>call ddu#ui#do_action('redraw')<CR>
	

	nnoremap <buffer><silent><expr> <CR>
	\	ddu#ui#get_item()->get('isTree', v:false) ?
	\	"<Cmd>call ddu#ui#do_action('itemAction', {'name': 'narrow'})<CR>" :
	\	"<Cmd>call ddu#ui#do_action('itemAction')<CR>"

	nnoremap <buffer><silent> ..
	\	<Cmd>call ddu#ui#do_action('itemAction', {'name': 'narrow','params': {'path': '..'}})<CR>

	nnoremap <buffer><silent> h <Cmd>call ddu#ui#do_action('collapseItem')<CR>
	nnoremap <buffer><silent> l <Cmd>call ddu#ui#do_action('expandItem', {'mode': 'toggle'})<CR>
	nnoremap <buffer><silent> q <Cmd>call ddu#ui#do_action('quit')<CR>
	nnoremap <buffer><silent> cp <Cmd>call ddu#ui#do_action('itemAction', {'name': 'copy'})<CR>
	nnoremap <buffer><silent> p <Cmd>call ddu#ui#do_action('itemAction', {'name': 'paste'})<CR>
	nnoremap <buffer><silent> dd <Cmd>call ddu#ui#do_action('itemAction', {'name': 'delete'})<CR>
	nnoremap <buffer><silent> r <Cmd>call ddu#ui#do_action('itemAction', {'name': 'rename'})<CR>
	nnoremap <buffer><silent> mv <Cmd>call ddu#ui#do_action('itemAction', {'name': 'move'})<CR>
	nnoremap <buffer><silent> n <Cmd>call ddu#ui#do_action('itemAction', {'name': 'newFile'})<CR>
	nnoremap <buffer><silent> mk <Cmd>call ddu#ui#do_action('itemAction', {'name': 'newDirectory'})<CR>
	nnoremap <buffer><silent> yy <Cmd>call ddu#ui#do_action('itemAction', {'name': 'yank'})<CR>
endfunction

function! ToggleHidden()
  const current = ddu#custom#get_current(b:ddu_ui_name)
  const source_options = get(current, 'sourceOptions', {})
  const source_options_all = get(source_options, '_', {})
  const matchers = get(source_options_all, 'matchers', [])
  return empty(matchers) ? ['matcher_hidden'] : []
endfunction

"--------------------------------------------------------------------------
"ctags setting
set tags=./.tags;$HOME
nnoremap <C-]> g<C-]>

function! s:execute_ctags() abort
  " 探すタグファイル名
  let tag_name = '.tags'
  " ディレクトリを遡り、タグファイルを探し、パス取得
  let tags_path = findfile(tag_name, '.;')
  " タグファイルパスが見つからなかった場合
  if tags_path ==# ''
    return
  endif

  " タグファイルのディレクトリパスを取得
  " `:p:h`の部分は、:h filename-modifiersで確認
  let tags_dirpath = fnamemodify(tags_path, ':p:h')
  " 見つかったタグファイルのディレクトリで、ctagsを非同期実行（出力は破棄）
  call job_start(['ctags', '-R', '-f', tag_name], {
        \ 'cwd': tags_dirpath,
        \ 'in_io': 'null', 'out_io': 'null', 'err_io': 'null',
        \ })
endfunction

autocmd MyAutoCmd BufWritePost * call s:execute_ctags()

"--------------------------------------------------------------------------
"ack.vim setting

let g:ackprg = 'ag --nogroup --nocolor --column'
nnoremap <Leader>fm :Ack!<space>

"--------------------------------------------------------------------------
"window movement

nnoremap s <Nop>

nnoremap sj <C-w>j
nnoremap sk <C-w>k
nnoremap sl <C-w>l
nnoremap sh <C-w>h

nnoremap sJ <C-w>J
nnoremap sK <C-w>K
nnoremap sL <C-w>L
nnoremap sH <C-w>H

nnoremap st :<C-u>tabnew<CR>
nnoremap sn gt
nnoremap sN gT

nnoremap s= <C-w>=
nnoremap sw <C-w>w
nnoremap so <C-w>_<C-w>|
nnoremap sO <C-w>=

nnoremap ]b :<C-u>bn<CR>
nnoremap [b :<C-u>bp<CR>

nnoremap sv :<C-u>vs<CR>
nnoremap sp :<C-u>sp<CR>
nnoremap sq :<C-u>q<CR>
nnoremap sQ :<C-u>bd<CR>

if dein#is_available('vim-submode')
call submode#enter_with('bufmove', 'n', '', 's>', '<C-w>>')
call submode#enter_with('bufmove', 'n', '', 's<', '<C-w><')
call submode#enter_with('bufmove', 'n', '', 's+', '<C-w>+')
call submode#enter_with('bufmove', 'n', '', 's-', '<C-w>-')
call submode#map('bufmove', 'n', '', '>', '<C-w>>')
call submode#map('bufmove', 'n', '', '<', '<C-w><')
call submode#map('bufmove', 'n', '', '+', '<C-w>+')
call submode#map('bufmove', 'n', '', '-', '<C-w>-')
endif

"--------------------------------------------------------------------------
" fzf setting
nnoremap <Leader>fb :Buffers<CR>
nnoremap <Leader>ff :Files<CR>
"nmap r :Tags<CR>
nnoremap <Leader>fa :Ag<CR>

"--------------------------------------------------------------------------
"git setting
nnoremap <silent> <Leader>gs :G status<CR>
nnoremap <silent> <Leader>ga :Gwrite<CR>
nnoremap <silent> <Leader>gcv :G commit -v<CR>
nnoremap          <Leader>gcm :G commit -a -m ""<Left>
nnoremap          <Leader>gco :G checkout 
nnoremap          <Leader>gcb :G checkout -b 
nnoremap <silent> <Leader>gb :G blame<CR>
nnoremap <silent> <Leader>gd :Gdiff<CR>
nnoremap <silent> <Leader>gm :Gmerge<CR>
nnoremap <silent> <Leader>gps :G push<CR>
nnoremap <silent> <Leader>gpl :G pull<CR>
nnoremap <silent> <Leader>gbr :G branch<CR>

" colorscheme を変えても消えないよう ColorScheme で再設定する
function! s:gitgutter_highlight() abort
  highlight GitGutterAdd    guifg=#009900 ctermfg=2
  highlight GitGutterChange guifg=#bbbb00 ctermfg=3
  highlight GitGutterDelete guifg=#ff2222 ctermfg=1
endfunction
call s:gitgutter_highlight()
autocmd MyAutoCmd ColorScheme * call s:gitgutter_highlight()

"--------------------------------------------------------------------------
" test setting
let test#strategy = "dispatch"
let test#go#runner = 'gotest'

nnoremap <silent> <Leader>tn :TestNearest<CR>
nnoremap <silent> <Leader>tf :TestFile<CR>
nnoremap <silent> <Leader>ts :TestSuite<CR>
nnoremap <silent> <Leader>tl :TestLast<CR>
nnoremap <silent> <Leader>tv :TestVisit<CR>
nnoremap <silent> <Leader>tc :GoCover<CR>
nnoremap <silent> <Leader>tC :GoCoverClearAll<CR>

"--------------------------------------------------------------------------
"html setting

autocmd MyAutoCmd FileType html setlocal sw=2 sts=2 ts=4 et

"--------------------------------------------------------------------------
"php setting

autocmd MyAutoCmd FileType php setlocal sw=4 sts=4 ts=4 et

"--------------------------------------------------------------------------
"cpp setting

autocmd MyAutoCmd FileType cpp setlocal sw=4 sts=4 ts=4 et
autocmd MyAutoCmd FileType cpp ClangFormatAutoEnable

"--------------------------------------------------------------------------
"lsp

if !empty(globpath(&rtp, 'autoload/lsp.vim'))

function! s:on_lsp_buffer_enabled() abort
  setlocal omnifunc=lsp#complete
  setlocal signcolumn=yes
  nmap <buffer> gd <plug>(lsp-definition)
  nmap <buffer> gi <plug>(lsp-implementation)
  nmap <buffer> <Leader>rn <plug>(lsp-rename)
  nmap <buffer> <Leader>d <plug>(lsp-type-definition)
  nmap <buffer> <Leader>rf <plug>(lsp-references)
  inoremap <buffer> <expr> <cr> pumvisible() ? "\<c-y>\<cr>" : "\<cr>"
endfunction

autocmd MyAutoCmd User lsp_buffer_enabled call s:on_lsp_buffer_enabled()
command! LspDebug let lsp_log_verbose=1 | let lsp_log_file = expand('~/lsp.log')

let g:lsp_diagnostics_enabled = 1
let g:lsp_diagnostics_echo_cursor = 1
let g:lsp_diagnostics_echo_delay = 500
let g:lsp_diagnostics_float_cursor = 1
let g:lsp_diagnostics_float_insert_mode_enabled = 1
let g:lsp_diagnostics_highlights_enabled = 1
let g:lsp_diagnostics_highlights_insert_mode_enabled = 1
let g:lsp_diagnostics_signs_enabled = 1
let g:lsp_diagnostics_virtual_text_enabled = 0
let g:lsp_text_edit_enabled = 1
let g:lsp_preview_float = 1
let g:lsp_settings_filetype_go = ['gopls', 'golangci-lint-langserver']

let g:lsp_settings = {}
let g:lsp_settings['gopls'] = {
  \  'workspace_config': {
  \    'usePlaceholders': v:true,
  \    'analyses': {
  \      'fillstruct': v:true,
  \    },
  \  },
  \  'initialization_options': {
  \    'usePlaceholders': v:true,
  \    'analyses': {
  \      'fillstruct': v:true,
  \    },
  \  },
  \}
endif

"--------------------------------------------------------------------------
" ddc.vim

" ddc.vim は InsertEnter で遅延ロードするので、設定は読み込み時に hook_source で行う
function! s:init_ddc() abort
  call ddc#custom#patch_global('ui', 'native')
  call ddc#custom#patch_global('sources', ['vim-lsp', 'around'])
  call ddc#custom#patch_global('sourceOptions', {
        \   '_': {
        \     'matchers': ['matcher_head'],
        \     'sorters': ['sorter_rank'],
        \     'converters': ['converter_remove_overlap'],
        \   },
        \   'around': {'mark': 'A'},
        \   'vim-lsp': {
        \     'mark': 'L',
        \     'forceCompletionPattern': '\.\w*|:\w*|->\w*',
        \   },
        \ })
  call ddc#custom#patch_global('sourceParams', {
        \ 'around': {'maxSize': 500},
        \ })
  call ddc#enable()
endfunction
call dein#set_hook('ddc.vim', 'hook_source', function('s:init_ddc'))

set completeopt+=menuone


"--------------------------------------------------------------------------
" snippet

" ultisnips
let g:UltiSnipsExpandTrigger="<C-u>"
let g:UltiSnipsJumpForwardTrigger="<space>"
let g:UltiSnipsJumpBackwardTrigger="<s-tab>"

"--------------------------------------------------------------------------
" vim-terraform

let g:terraform_align=1
let g:terraform_fold_sections=1
let g:terraform_fmt_on_save=1

"--------------------------------------------------------------------------
" quickrun

let g:quickrun_config = get(g:, 'quickrun_config', {})

let g:quickrun_config._ = {
\   'runner'    : 'job',
\   'outputter' : 'error',
\   'outputter/error/success' : 'buffer',
\   'outputter/error/error'   : 'quickfix',
\   'outputter/buffer/split'  : ':rightbelow 8sp',
\   'outputter/buffer/close_on_empty' : 1,
\}

let g:quickrun_config["gobuild"] = {
\   'command': 'go',
\   'cmdopt' : './...',
\   'exec': '%c build %o',
\}

let g:quickrun_config["goerrcheck"] = {
\   'command': 'errcheck',
\   'cmdopt' : '-blank -ignoretests ./...',
\   'exec': '%c %o',
\}

 " autocmd BufWritePost *.go :QuickRun gobuild
 " autocmd BufWritePost *.go :QuickRun goerrcheck
