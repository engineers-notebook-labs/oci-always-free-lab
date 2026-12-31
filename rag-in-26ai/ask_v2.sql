-- Version 2: find by chunk, answer from the whole note. Same 6 questions as the quiz, then one it cannot know.
set long 20000 longchunksize 20000 pages 0 lines 110 feedback off
prompt === 1 gc buffer busy
select ask_notes('Inserts are fast on one RAC node but slow when the application runs on both nodes. Top wait is gc buffer busy acquire. Why?') from dual;
prompt === 2 169.254 addresses
select ask_notes('What are the 169.254.x.x addresses on my Oracle RAC private network interface?') from dual;
prompt === 3 misscount
select ask_notes('What is the default value of the Oracle Clusterware parameter misscount on Linux, and what is disktimeout?') from dual;
prompt === 4 split brain
select ask_notes('In a 2-node Oracle RAC cluster the private interconnect breaks. Which node survives, and why?') from dual;
prompt === 5 ping works
select ask_notes('My RAC node got evicted but ping between the private IPs works fine. What is the most likely cause and how do I test it?') from dual;
prompt === 6 patch
select ask_notes('I applied a Release Update on all RAC nodes but the fix still doesn''t work. What did I probably miss?') from dual;
prompt === 7 a question it cannot know
select ask_notes('How do I configure Oracle GoldenGate for a downstream capture?') from dual;
