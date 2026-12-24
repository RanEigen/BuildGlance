-- 本项目构建系统基于Shake实现

import Development.Shake

main :: IO ()
main = shakeArgs
  shakeOptions
    { shakeFiles = "_build/.shake"
    , shakeThreads = 0
    }
  $ do
    let binary = "_build/buildglance"

    want [binary]

    binary %> \out -> do
      sources <-
        getDirectoryFiles
          ""
          ["app//*.hs", "src//*.hs"]

      need ("Shakefile.hs" : sources)

      cmd_
        "ghc"
        [ "--make"
        , "-XGHC2024"
        , "-Wall"
        , "-O1"
        , "-threaded"
        , "-rtsopts"
        , "-isrc"
        , "-iapp"
        , "-outputdir"
        , "_build/obj"
        , "app/Main.hs"
        , "-o"
        , out
        ]

    phony "run" $ do
      need [binary]
      cmd_ binary

    phony "check" $ do
      cmd_
        "ghc"
        [ "--make"
        , "-XGHC2024"
        , "-Wall"
        , "-fno-code"
        , "-isrc"
        , "-iapp"
        , "app/Main.hs"
        ]

    phony "clean" $
      removeFilesAfter "_build" ["//*"]
