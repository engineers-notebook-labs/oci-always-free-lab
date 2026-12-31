-- The same questions, now with the document. Then one question each that the document cannot answer.
set long 20000 longchunksize 20000 pages 0 lines 100 trimout on feedback off
column answer format a100 word_wrapped
prompt === 1 carry-over (policy PDF)
select ask_doc('travel-leave-policy.pdf', 'At Bluefield Labs, how many unused leave days can I carry over to next year, and until when must I use them?') answer from dual;
prompt === 2 business class (policy PDF)
select ask_doc('travel-leave-policy.pdf', 'At Bluefield Labs, can I fly business class on a 7-hour flight?') answer from dual;
prompt === 3 late expense claim (policy PDF)
select ask_doc('travel-leave-policy.pdf', 'At Bluefield Labs, I submitted my expense claim 100 days after the trip. Will it be paid?') answer from dual;
prompt === 4 the Ass and the Grasshopper (story book)
select ask_doc('aesop.txt', 'In Aesop''s fable The Ass and the Grasshopper, what did the Ass decide to eat, and what happened to him?') answer from dual;
prompt === 5 the Wolf and the Crane (story book)
select ask_doc('aesop.txt', 'In Aesop''s fable The Wolf and the Crane, what payment did the Crane get?') answer from dual;
prompt === 6 not in the PDF
select ask_doc('travel-leave-policy.pdf', 'Can I bring my dog to the office?') answer from dual;
prompt === 7 not in the book
select ask_doc('aesop.txt', 'Which spaceship did the Fox build to reach the Moon?') answer from dual;
