(defsystem "inject"
  :description "Stick pieces of text into MS Word documents."
  :author      "Denes Cselovszki <denes.cselovszky@gmail.com>"
  :version     "0.01"
  :depends-on  ("ccom3" "msoffice" "wax")
  :serial      t
  :components  ((:file "package")
                (:file "inject")))
