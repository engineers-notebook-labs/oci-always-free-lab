-- Put the embedding model INSIDE the database (run as RAGLAB)
exec dbms_vector.load_onnx_model('MODEL_DIR', 'all_MiniLM_L12_v2.onnx', 'MINILM')
select vector_dimension_count(vector_embedding(minilm using 'hello' as data)) numbers_per_text from dual;
