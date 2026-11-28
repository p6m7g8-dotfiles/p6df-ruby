# shellcheck shell=bash
######################################################################
#<
#
# Function: p6df::modules::ruby::deps()
#
#>
######################################################################
p6df::modules::ruby::deps() {
  ModuleDeps=(
    p6m7g8-dotfiles/p6df-zsh
    p6m7g8-dotfiles/p6df-git
    rbenv/rbenv
    rbenv/ruby-build
    jf/rbenv-gemset
    ohmyzsh/ohmyzsh:plugins/bundler
    ohmyzsh/ohmyzsh:plugins/ruby
  )
}

######################################################################
#<
#
# Function: p6df::modules::ruby::aliases::init(_module, _dir)
#
#  Args:
#	_module -
#	_dir -
#
#>
######################################################################
p6df::modules::ruby::aliases::init() {

  local _module="$1"
  local _dir="$2"
  p6_alias "p6_bundle" "p6df::modules::ruby::cli::bundle"

  p6_return_void
}

######################################################################
#<
#
# Function: p6df::modules::ruby::langmgr::init()
#
#  Environment:	 P6_DFZ_SRC_DIR
#>
######################################################################
p6df::modules::ruby::langmgr::init() {

  p6df::core::lang::mgr::init "$P6_DFZ_SRC_DIR/rbenv/rbenv" "rb"

  p6_return_void
}

######################################################################
#<
#
# Function: p6df::modules::ruby::home::symlinks()
#
#  Environment:	 HOME P6_DFZ_SRC_DIR P6_DFZ_SRC_P6M7G8_DOTFILES_DIR
#>
######################################################################
p6df::modules::ruby::home::symlinks() {

  p6_dir_mk "$P6_DFZ_SRC_DIR/rbenv/rbenv/plugins"
  p6_file_symlink "$P6_DFZ_SRC_DIR/rbenv/ruby-build" "$P6_DFZ_SRC_DIR/rbenv/rbenv/plugins/ruby-build"
  p6_file_symlink "$P6_DFZ_SRC_DIR/jf/rbenv-gemset" "$P6_DFZ_SRC_DIR/rbenv/rbenv/plugins/rbenv-gemset"

  p6_file_symlink "$P6_DFZ_SRC_P6M7G8_DOTFILES_DIR/p6df-ruby/share/.gemrc" "$HOME/.gemrc"
  p6_file_symlink "$P6_DFZ_SRC_P6M7G8_DOTFILES_DIR/p6df-ruby/share/.riplrc" "$HOME/.riplrc"
  p6_file_symlink "$P6_DFZ_SRC_P6M7G8_DOTFILES_DIR/p6df-ruby/share/.pryrc" "$HOME/.pryrc"

  p6_return_void
}

######################################################################
#<
#
# Function: p6df::modules::ruby::external::brews()
#
#>
######################################################################
p6df::modules::ruby::external::brews() {

  # ruby-build deps; ruby < 3.4 does not build against openssl@4
  p6df::core::homebrew::cli::brew::install openssl@3
  p6df::core::homebrew::cli::brew::install readline
  p6df::core::homebrew::cli::brew::install libyaml
  p6df::core::homebrew::cli::brew::install gmp

  p6_return_void
}

######################################################################
#<
#
# Function: p6df::modules::ruby::langs()
#
#  Environment:	 P6_DFZ_SRC_DIR
#>
######################################################################
p6df::modules::ruby::langs() {

  p6_run_dir "$P6_DFZ_SRC_DIR/rbenv/rbenv" p6_git_cli_pull_rebase_autostash_ff_only
  p6_run_dir "$P6_DFZ_SRC_DIR/rbenv/ruby-build" p6_git_cli_pull_rebase_autostash_ff_only
  p6_run_dir "$P6_DFZ_SRC_DIR/jf/rbenv-gemset" p6_git_cli_pull_rebase_autostash_ff_only

  # get the shiny one
  local latest=$(p6df::modules::ruby::rbenv::latest)
  # nuke the old one
  local previous=$(p6df::modules::ruby::rbenv::latest::installed)
  if [[ -n "$previous" && "$previous" != "$latest" ]]; then
    rbenv uninstall -f "$previous"
  fi
  rbenv install "$latest"
  rbenv global "$latest"
  rbenv rehash

  gem install brakeman
  gem install bundler
  gem install bundler-audit
  gem install cucumber
  gem install enum
  gem install fasterer
  gem install foreman
  # gem install gherkin
  gem install guard-rspec
  gem install pry
  gem install pry-bond
  gem install pry-byebug
  gem install pry-coolline
  gem install pry-stack_explorer
  gem install reek
  gem install rubocop
  gem install simplecov
  gem install sorbet
  gem install sorbet-runtime
  gem install stackprof
  gem install tapioca

  # versions pinned by .ruby-version in bid-ops-development, arkestro-kubernetes-manifests, p6m7g8
  local ver
  for ver in 3.2.2 3.3.6 3.4.2; do
    rbenv install -s "$ver"
  done

  rbenv rehash

  p6_return_void
}

######################################################################
#<
#
# Function: p6df::modules::ruby::vscodes()
#
#>
######################################################################
p6df::modules::ruby::vscodes() {

  p6df::modules::vscode::extension::install Shopify.ruby-lsp
  p6df::modules::vscode::extension::install KoichiSasada.vscode-rdbg
  p6df::modules::vscode::extension::install sorbet.sorbet-vscode-extension
  p6df::modules::vscode::extension::install bung87.vscode-gemfile

  p6_return_void
}

######################################################################
#<
#
# Function: p6df::modules::ruby::vscodes::config()
#
#>
######################################################################
p6df::modules::ruby::vscodes::config() {

  cat <<'EOF'
  "[ruby]": {
    "editor.defaultFormatter": "Shopify.ruby-lsp"
  }
EOF

  p6_return_void
}

######################################################################
#<
#
# Function: str str = p6df::modules::ruby::prompt::runtime()
#
#  Returns:
#	str - str
#
#>
######################################################################
p6df::modules::ruby::prompt::runtime() {

  local gemset=$(rbenv gemset active 2>/dev/null | p6_filter_column_pluck 1)

  local str=""
  if p6_string_blank_NOT "$gemset" && ! p6_string_eq "$gemset" "no"; then
    str="$(p6_string_space_pad "gemset:" 16)$gemset"
  fi

  p6_return_str "$str"
}

######################################################################
#<
#
# Function: str str = p6df::modules::ruby::prompt::lang()
#
#  Returns:
#	str - str
#
#>
######################################################################
p6df::modules::ruby::prompt::lang() {

  local str
  str=$(p6df::core::lang::prompt::lang \
    "rb" \
    "rbenv version-name 2>/dev/null" \
    "ruby -v | p6_filter_column_pluck 2")

  p6_return_str "$str"
}

######################################################################
#<
#
# Function: words ruby = p6df::modules::ruby::prompt::env()
#
#  Returns:
#	words - ruby
#
#  Environment:	 RBENV_ROOT
#>
######################################################################
p6df::modules::ruby::prompt::env() {

  p6_return_words 'ruby' '$RBENV_ROOT'
}

