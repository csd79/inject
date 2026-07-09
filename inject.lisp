;;;; -*- Mode: Common-Lisp; Author: denes.cselovszky@gmail.com -*- 
                                                                              ;

(in-package #:inject)
#.(enable-ccom-syntax)


(defun clean-string (string)
  (if (eq string :empty)
    ""
    (str:trim (str:unwords (str:words string)))))



;; ----------------------------------------------------------------------
;; Utils


(defun set-formfield (doc label value)
  (setf (?'result (!'item (?'formfields doc) label))
        value))


(defun set-checkbox (doc label value)
  (setf (?'value (?'checkbox (!'item (?'formfields doc) label)))
        (and value t)))


(defun select-bookmark (document bookmark &key (if-not-found :skip))
  (cclet* ((bookmarks (?'bookmarks document))
           (exists-p  (!'exists bookmarks bookmark))
           (item      (when exists-p (!'item bookmarks bookmark))))
    (cond (exists-p
           ;; When bookmark exists, select it and return the selection
           (!'select item)
           (?'selection (?'activewindow document)))
          ((eq if-not-found :error)
           ;; When it doesn't and IF-NOT-FOUND is set to :ERROR, raise an error
           (error "Bookmark ~a not found!" bookmark))
          ;; Otherwise, just return NIL
          (t nil))))


(defun set-bookmark (document bookmark string &key (if-not-found :skip))
  ;; TYPETEXT will not overwrite selection if the new string is ""...
  (cclet* ((notnull (if (string= string "") " " string))
           (select  (select-bookmark document bookmark :if-not-found if-not-found)))
    (when select
      (!'typetext select notnull)
      (when (string= string "")
        (!'typebackspace select)))))


(defparameter *formfield-types*
  '((-1 "wdFieldEmpty: Empty field. Acts as a placeholder for field content that has not yet been added. A field added by pressing Ctrl+F9 in the user interface is an Empty field.")
    (3 "wdFieldRef: Ref field.")
    (4 "wdFieldIndexEntry: XE (Index Entry) field.")
    (5 "wdFieldFootnoteRef: FootnoteRef field. Not available through the Field dialog box. Inserted programmatically or interactively.")
    (6 "wdFieldSet: Set field.")
    (7 "wdFieldIf: If field.")
    (8 "wdFieldIndex: Index field.")
    (9 "wdFieldTOCEntry: TOC (Table of Contents Entry) field.")
    (10 "wdFieldStyleRef: StyleRef field.")
    (11 "wdFieldRefDoc: RD (Reference Document) field.")
    (12 "wdFieldSequence: Seq (Sequence) field.")
    (13 "wdFieldTOC: TOC (Table of Contents) field.")
    (14 "wdFieldInfo: Info field.")
    (15 "wdFieldTitle: Title field.")
    (16 "wdFieldSubject: Subject field.")
    (17 "wdFieldAuthor: Author field.")
    (18 "wdFieldKeyWord: Keywords field.")
    (19 "wdFieldComments: Comments field.")
    (20 "wdFieldLastSavedBy: LastSavedBy field.")
    (21 "wdFieldCreateDate: CreateDate field.")
    (22 "wdFieldSaveDate: SaveDate field.")
    (23 "wdFieldPrintDate: PrintDate field.")
    (24 "wdFieldRevisionNum: RevNum field.")
    (25 "wdFieldEditTime: EditTime field.")
    (26 "wdFieldNumPages: NumPages field.")
    (27 "wdFieldNumWords: NumWords field.")
    (28 "wdFieldNumChars: NumChars field.")
    (29 "wdFieldFileName: FileName field.")
    (30 "wdFieldTemplate: Template field.")
    (31 "wdFieldDate: Date field.")
    (32 "wdFieldTime: Time field.")
    (33 "wdFieldPage: Page field.")
    (34 "wdFieldExpression: = (Formula) field.")
    (35 "wdFieldQuote: Quote field.")
    (36 "wdFieldInclude: Include field. Cannot be added through the Field dialog box, but can be added interactively or through code.")
    (37 "wdFieldPageRef: PageRef field.")
    (38 "wdFieldAsk: Ask field.")
    (39 "wdFieldFillIn: Fill-In field.")
    (40 "wdFieldData: Data field.")
    (41 "wdFieldNext: Next field.")
    (42 "wdFieldNextIf: NextIf field.")
    (43 "wdFieldSkipIf: SkipIf field.")
    (44 "wdFieldMergeRec: MergeRec field.")
    (45 "wdFieldDDE: DDE field. No longer available through the Field dialog box, but supported for documents created in earlier versions of Word.")
    (46 "wdFieldDDEAuto: DDEAuto field. No longer available through the Field dialog box, but supported for documents created in earlier versions of Word.")
    (47 "wdFieldGlossary: Glossary field. No longer supported in Word.")
    (48 "wdFieldPrint: Print field.")
    (49 "wdFieldFormula: EQ (Equation) field.")
    (50 "wdFieldGoToButton: GoToButton field.")
    (51 "wdFieldMacroButton: MacroButton field.")
    (52 "wdFieldAutoNumOutline: AutoNumOut field.")
    (53 "wdFieldAutoNumLegal: AutoNumLgl field.")
    (54 "wdFieldAutoNum: AutoNum field.")
    (55 "wdFieldImport: Import field. Cannot be added through the Field dialog box, but can be added interactively or through code.")
    (56 "wdFieldLink: Link field.")
    (57 "wdFieldSymbol: Symbol field.")
    (58 "wdFieldEmbed: Embedded field.")
    (59 "wdFieldMergeField: MergeField field.")
    (60 "wdFieldUserName: UserName field.")
    (61 "wdFieldUserInitials: UserInitials field.")
    (62 "wdFieldUserAddress: UserAddress field.")
    (63 "wdFieldBarCode: BarCode field.")
    (64 "wdFieldDocVariable: DocVariable field.")
    (65 "wdFieldSection: Section field.")
    (66 "wdFieldSectionPages: SectionPages field.")
    (67 "wdFieldIncludePicture: IncludePicture field.")
    (68 "wdFieldIncludeText: IncludeText field.")
    (69 "wdFieldFileSize: FileSize field.")
    (70 "wdFieldFormTextInput: FormText field.")
    (71 "wdFieldFormCheckBox: FormCheckBox field.")
    (72 "wdFieldNoteRef: NoteRef field.")
    (73 "wdFieldTOA: TOA (Table of Authorities) field.")
    (74 "wdFieldTOAEntry: TOA (Table of Authorities Entry) field.")
    (75 "wdFieldMergeSeq: MergeSeq field.")
    (77 "wdFieldPrivate: Private field.")
    (78 "wdFieldDatabase: Database field.")
    (79 "wdFieldAutoText: AutoText field.")
    (80 "wdFieldCompare: Compare field.")
    (81 "wdFieldAddin: Add-in field. Not available through the Field dialog box. Used to store data that is hidden from the user interface.")
    (82 "wdFieldSubscriber: Macintosh only. For information about this constant, consult the language reference Help included with Microsoft Office Macintosh Edition.")
    (83 "wdFieldFormDropDown: FormDropDown field.")
    (84 "wdFieldAdvance: Advance field.")
    (85 "wdFieldDocProperty: DocProperty field.")
    (87 "wdFieldOCX: OCX field. Cannot be added through the Field dialog box, but can be added through code by using the AddOLEControl method of the Shapes collection or of the InlineShapes collection.")
    (88 "wdFieldHyperlink: Hyperlink field.")
    (89 "wdFieldAutoTextList: AutoTextList field.")
    (90 "wdFieldListNum: ListNum field.")
    (91 "wdFieldHTMLActiveX: HTMLActiveX field. Not currently supported.")
    (92 "wdFieldBidiOutline: BidiOutline field.")
    (93 "wdFieldAddressBlock: AddressBlock field.")
    (94 "wdFieldGreetingLine: GreetingLine field.")
    (95 "wdFieldShape: Shape field. Automatically created for any drawn picture.")
    (96 "wdFieldCitation: Citation field.")
    (97 "wdFieldBibliography: Bibliography field.")
    (98 "wdFieldMergeBarcode: MergeBarcode field.")
    (99 "wdFieldDisplayBarcode: DisplayBarcode field.")))


#|(defun list-formfields (docfile)
  (with-property-accessors
    (setf (property-accessors-on) t)
      (with-document (:doc doc :open docfile :save nil :close t)
        (cclet* ((formfields (?'formfields doc)))
          (loop for i from 1 upto (?'count formfields) doing
                (cclet* ((formfield (!'item formfields i)))
                  (format t "Number: ~a; Name: ~a; Type: ~a; Enabled: ~a~%" i
                          (?'name formfield)
                          (second (assoc (?'type formfield)
                                         *formfield-types*))
                          (?'enabled formfield))))))))|#
(defun list-formfields (docfile)
  (with-document (:doc doc :open docfile :save nil :close t)
    (cclet* ((formfields (?'formfields doc)))
      (loop for i from 1 upto (?'count formfields) doing
            (cclet* ((formfield (!'item formfields i)))
              (format t "Number: ~a; Name: ~a; Type: ~a; Enabled: ~a~%" i
                      (?'name formfield)
                      (second (assoc (?'type formfield)
                                     *formfield-types*))
                      (?'enabled formfield)))))))


#|(defun list-bookmarks (docfile)
  (with-property-accessors
    (setf (property-accessors-on) t)
      (with-document (:doc doc :open docfile :save nil :close t)
        (cclet* ((bookmarks (?'bookmarks doc)))
          (loop for i from 1 upto (?'count bookmarks) doing
                (cclet* ((bookmark (!'item bookmarks i)))
                  (format t "Number: ~a; Name: ~a~%" i
                          (?'name bookmark))))))))|#
(defun list-bookmarks (docfile)
  (with-document (:doc doc :open docfile :save nil :close t)
    (cclet* ((bookmarks (?'bookmarks doc)))
      (loop for i from 1 upto (?'count bookmarks) doing
            (cclet* ((bookmark (!'item bookmarks i)))
              (format t "Number: ~a; Name: ~a~%" i
                      (?'name bookmark)))))))


;; ----------------------------------------------------------------------
;; Mechanism


(defparameter *plist* '())
(defparameter *row-ids* #'(lambda (row) (format nil "Sor: ~a" row)))

#|(defmessenger inject-messenger ((err) field phase row function value row-arg-keys literals plist-keys plist-vals)
  "~2%Hiba a ~a mezõ értékének ~a közben:~%~a~&~a függvény: ~a~%~a~a~a   Hiba: ~a~%"
  field
  (case phase (:generator "generálása") (:injector "beszúrása"))
  (funcall *row-ids* row)
  (case phase (:generator "   Generáló") (:injector "   Beszúró"))
  function
  (if value (format nil "   Érték: ~a~%" value) "")
  (if row-arg-keys
    (format nil "   Érintett oszlopok: ~a~%" row-arg-keys)
    "")
  (if (or literals plist-vals)
    (format nil "   Egyéb lehetséges tényezõk: ~a~%" (append literals plist-vals))
    "")
  err)|#
(defun inject-messenger (description row)
  (destructuring-bind (&key field; targets row-args literals plist-keys generator injector
                            ;compd-gen compd-inj &allow-other-keys)
                            )
      description
    (defmessenger inject-messenger* ((err))
      "~2%Hiba a ~a mezõ kitöltése közben:~%"
      field
      )))



#|      (defmessenger inject-messenger* ((err) field targets row-args literals plist-keys generator injector compd-gen compd-inj row)
        "~2%Hiba a ~a mezõ értékének ~a közben:~%~a~&~a függvény: ~a~%~a~a~a   Hiba: ~a~%"
        field
        (case phase (:generator "generálása") (:injector "beszúrása"))
        (funcall *row-ids* row)
        (case phase (:generator "   Generáló") (:injector "   Beszúró"))
        function
        (if value (format nil "   Érték: ~a~%" value) "")
        (if row-arg-keys
          (format nil "   Érintett oszlopok: ~a~%" row-arg-keys)
          "")
        (if (or literals plist-vals)
          (format nil "   Egyéb lehetséges tényezõk: ~a~%" (append literals plist-vals))
          "")
        err)))|#


#|(defun act-on-description (description row document)
  (catch 'skip-field
    ;; Raw description
    (destructuring-bind (&key field targets row-args literals plist-keys generator injector
                              compd-gen compd-inj &allow-other-keys)
        description
      ;; Resolved argument lists
      (let ((row-args*  (mapcar #'(lambda (column) (xcref row column)) row-args))
            (plist-vals (mapcar #'(lambda (key) (getf *plist* key)) plist-keys)))
        ;; Do each target
        (dolist (target targets)
          ;; Generate value, skip to next field uppon error
          (let* ((args  (append row-args* literals plist-vals))
                 (value (skippable (condition
                                    'skip-field
                                    (inject-messenger field :generator row generator nil row-args
                                                      literals plist-keys nil))
                          (apply compd-gen args))))
            ;; Inject value, skip to next field uppon error
            (skippable (condition 'skip-field
                                  (inject-messenger field :injector row injector value row-args
                                                    literals plist-keys nil))
              (funcall compd-inj document target value))))))))|#
(defun act-on-description (description row document)
  (catch 'skip-field
    ;; Raw description
    (destructuring-bind (&key field targets row-args literals plist-keys generator injector
                              compd-gen compd-inj &allow-other-keys)
        description
      ;; Resolved argument lists
      (let ((row-args*  (mapcar #'(lambda (column) (xcref row column)) row-args))
            (plist-vals (mapcar #'(lambda (key) (getf *plist* key)) plist-keys)))
        ;; Uppon error, jump out of this function and on to the next field
        (skippable (condition 'skip-field (inject-messenger description row))
          ;; Do each target
          (dolist (target targets)
            ;; Generate value, skip to next field uppon error
            (let* ((args  (append row-args* literals plist-vals))
                   (value (apply compd-gen args)))
              ;; Inject value, skip to next field uppon error
              (funcall compd-inj document target value))))))))


(defun process-table (obj)
  (do-xarows (row r (source-data obj (get-state obj :inject-sourcekey)))
    (with-document (:doc doc :open (namestring (get-state obj :inject-doctemp))
                    :save nil :close t)
      (let ((outname (funcall (get-state obj :inject-outfile-fn) obj row)))
        (!'saveas2 doc (concatenate 'string outname ".docx"))
        (unwind-protect
            (dolist (description (get-state obj :inject-descripts))
              (act-on-description description row doc))
          (progn
            (!'save doc)
            (when (get-state obj :inject-save-pdf)
              (!'saveas2 doc (concatenate 'string outname ".pdf") +wd-format-pdf+))))))
    (disp obj "~a~%" (funcall (get-state obj :inject-dump-fn) row))
    (pstep obj)
    (pabort obj)))


(defun load-descriptions (file)
  (destructuring-bind (params descriptions)
      (load-forms file :count 2)
    (values params
            (mapcar #'(lambda (desc)
                        (destructuring-bind (&key generator injector &allow-other-keys)
                            desc
                          (append desc
                                  (list :compd-gen (compiled-fn generator)
                                        :compd-inj (compiled-fn injector)))))
                    descriptions))))


(defun injection (obj &key (plist '()) (greeting "") (row-ids nil))
  ;; Creating script obj, adding doctemplate and output filenames to it's state
  (let ((*plist* plist)
        (*row-ids* (or row-ids *row-ids*))
        (sourcekey (get-state obj :inject-sourcekey)))
    (wax::with-progress-new ("Generálás" obj)
      ;; Setting progress bar length
      (setf (pstep-limit obj)
            (xarray-actual-height 
             (source-data obj sourcekey)))
      (disp obj greeting)
      ;; Starting process
      (process-table obj))))


;; ----------------------------------------------------------------------
;; Mechanism


#|(defparameter *fff* "c:\\Users\\cselovszkid\\common-lisp\\dfsig\\Tanúsítványigénylés_TK neve.xlsx")
(defparameter *dt* "c:\\Users\\cselovszkid\\common-lisp\\dfsig\\Megrendelo_2_9-1_feloldott.docx")
(defparameter *out* "c:\\Users\\cselovszkid\\common-lisp\\dfsig\\grrr.docx")
(defparameter *f* "c:\\Users\\cselovszkid\\common-lisp\\dfsig\\tanusitvany-megrendelo.lisp")


(defun testy ()
  (let ((descriptions (with-open-file (file *f* :direction :input :external-format :default)
                        (read file))))
    (testx descriptions)))
|#











#.(disable-ccom-syntax)
