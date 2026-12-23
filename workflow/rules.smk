from glob import glob
import os
import shutil
import zipfile

PLAIN_MODULES = {'Module11', 'Module12'}

rule notebook2md:
    input:
        '{stem}.ipynb'
    output:
        '{stem}.md'
    shell:
        "jupyter nbconvert {input} --to markdown --TagRemovePreprocessor.enabled=True --TagRemovePreprocessor.remove_cell_tags remove_cell"
        
rule valify:
    input:
        '{stem}.md'
    output:
        '{stem}.vale'
    shell:
        'vale --no-wrap --no-exit {input} > {output}'


checkpoint otter_assign:
    input:
        '{path}/{stem}.ipynb'
    output:
        stem = directory('{path}/_build/{stem}_otter/'),
        student_tests = directory('{path}/_build/{stem}_otter/student/tests'),
        student_notebook = '{path}/_build/{stem}_otter/student/{stem}.ipynb',
        grader_notebook = '{path}/_build/{stem}_otter/autograder/{stem}.ipynb',
        grader_tests = directory('{path}/_build/{stem}_otter/autograder/tests'),
    shell:
        'otter assign {input} {output.stem}'

def get_extra_paths(wildcards):
    extras = []
    for pattern in ('*.csv', '*.tsv', '*.csv.gz', '*.tsv.gz'):
        extras.extend(glob(f"content/{wildcards.module}/{pattern}"))
    return extras


def get_otter_tests(learning_activity, wildcards, scope='student'):
    mod = wildcards["module"]
    
    path = f'content/{mod}'
    stem = f'{mod}_{learning_activity}'
    checkpoints.otter_assign.get(path = path, stem=stem, **wildcards)
    
    if not os.path.exists(f'content/{mod}/_build/{mod}_{learning_activity}_otter'):
        print('found no things at:', f'content/{mod}/{mod}_{learning_activity}_otter')
        return []
    
    
    
    prefix = f'content/{mod}/_build/{mod}_{learning_activity}_otter'
    
    questions = glob_wildcards(f'{prefix}/{scope}/tests/{{q}}.py')
    return expand(f'{prefix}/{scope}/tests/{{q}}.py', q = questions.q)


def zip_inputs(wildcards):
    mod = wildcards.module
    if mod in PLAIN_MODULES:
        inputs = {
            'raw_files': get_extra_paths(wildcards),
            'walkthrough_tests': glob(f'content/{mod}/_colab/walkthrough-tests/*'),
            'lab_tests': glob(f'content/{mod}/_colab/lab-tests/*'),
        }
        return inputs
    return {
        'raw_files': get_extra_paths(wildcards),
        'walkthrough_tests': get_otter_tests('walkthrough', wildcards),
        'lab_tests': get_otter_tests('lab', wildcards),
    }
        
        
rule zip_tests:
    input:
        unpack(zip_inputs)
    output:
        student_packed_zip = 'content/{module}/_build/{module}_files.zip'
    run:
        os.makedirs(os.path.dirname(str(output["student_packed_zip"])), exist_ok=True)
        with zipfile.ZipFile(str(output["student_packed_zip"]), mode = 'w') as handle:
            
            print('Packing walkthrough', input['walkthrough_tests'])
            for path in input['walkthrough_tests']:
                name = os.path.basename(path)
                if not name.startswith('.'):
                    handle.write(path, arcname = 'walkthrough-tests/' + name)
            
            print('Packing lab', input['lab_tests'])
            for path in input['lab_tests']:
                name = os.path.basename(path)
                if not name.startswith('.'):
                    handle.write(path, arcname = 'lab-tests/' + name)
            written = set()
            
            print('Packing raw', input['raw_files'])
            for path in input['raw_files']:
                name = os.path.basename(path)
                if not name.startswith('.') and (name not in written):
                    written.add(name)
                    handle.write(path, arcname = name)


def deploy_notebook_inputs(wildcards):
    mod = wildcards.module
    activity = wildcards.activity
    stem = f'{mod}_{activity}'
    if mod in PLAIN_MODULES:
        intended = f'content/{mod}/{stem}_INTENDED.ipynb'
        student = f'content/{mod}/{stem}.ipynb'
        return {
            'student_notebook': student,
            'solution_notebook': intended if os.path.exists(intended) else student,
        }
    return {
        'student_notebook': f'content/{mod}/_build/{stem}_otter/student/{stem}.ipynb',
        'solution_notebook': f'content/{mod}/_build/{stem}_otter/autograder/{stem}.ipynb',
    }


rule deploy_notebook:
    input:
        unpack(deploy_notebook_inputs)
    output:
        student_notebook = '_workfiles/{module}/{module}_{activity}.ipynb',
        solution_notebook = '_workfiles/{module}/{module}_{activity}_SOLUTION.ipynb',
    run:
        os.makedirs(os.path.dirname(str(output.student_notebook)), exist_ok=True)
        shutil.copy2(str(input.student_notebook), str(output.student_notebook))
        shutil.copy2(str(input.solution_notebook), str(output.solution_notebook))
        
rule deploy_zip:
    input:
        'content/{module}/_build/{module}_files.zip'
    output:
        '_workfiles/{module}/{module}_files.zip'
    shell:
        "cp {input} {output}"
        


def get_files_from_book_config(wildcards):
    
    book_yaml_path = f'tocs/{wildcards["book"]}_toc.yml'
    book_structure = yaml.full_load(open(book_yaml_path))
    
    root_index_file = book_structure['root'] + '.md' # Assumption
    
    found, missing = search_files_in_yaml(book_structure)
    
    return [root_index_file] + found+missing
    
    
rule bookify_walkthrough:
    input:
        '_workfiles/{module}/{module}_walkthrough_SOLUTION.ipynb'
    output:
        "content/{module}/{module}_walkthrough_book.ipynb"
    shell:
        "cp {input} {output}"

rule bookify_lab:
    input:
        '_workfiles/{module}/{module}_lab.ipynb',
    output:
        "content/{module}/{module}_lab_book.ipynb"
    shell:
        "cp {input} {output}"
        
rule render_book:
    input:
        toc_file = 'tocs/{book}_toc.yml',
        book_files = get_files_from_book_config,
        config = '_config.yml'
    output:
        directory('_book/{book}/')
    shell:
        "jupyter-book build --config {input.config} --toc {input.toc_file} --path-output {output} ."
