function mkcd --description "Creates a directory (and parents) and changes into it"
  mkdir -p $argv[1]; and cd $argv[1]
end
