# frozen_string_literal: true

target :lib do
  check "lib"
  signature "sig"

  library "cgi"
  library "pp"
  library "strscan"

  # Ignored because it requires other libraries.
  ignore "lib/prism/translation"

  # Ignored because we do not want to overlap with the C extension.
  ignore "lib/prism/ffi.rb"
end
