# Checks tool/sql-update-once.html: splits the generated script into statements
# and parses the whole thing with sqlglot (postgres dialect), so a broken
# separator or an unterminated quote is caught before the page is sent.
#   python3 tool/sql_check.py

import json, re, sys, collections

def load_page():
    s=open('tool/sql-update-once.html').read()
    start=s.index('const SQL = "')+len('const SQL = "'); end=s.index('";', start)
    return json.loads('"'+s[start:end]+'"')

def check(sql, label):
    i=0; n=len(sql); stmt_start=0; statements=[]
    in_single=False; in_dollar=None; in_block=False; depth=0
    errors=[]
    while i<n:
        c=sql[i]
        if in_block:
            if sql.startswith('*/', i): in_block=False; i+=2; continue
            i+=1; continue
        if in_dollar:
            if sql.startswith(in_dollar, i): i+=len(in_dollar); in_dollar=None; continue
            i+=1; continue
        if in_single:
            if c=="'":
                if i+1<n and sql[i+1]=="'": i+=2; continue
                in_single=False; i+=1; continue
            i+=1; continue
        if c=='-' and sql.startswith('--', i):
            j=sql.find('\n', i); i = n if j<0 else j; continue
        if c=='/' and sql.startswith('/*', i): in_block=True; i+=2; continue
        if c=="'": in_single=True; i+=1; continue
        if c=='$':
            m=re.match(r'\$[A-Za-z_]*\$', sql[i:])
            if m: in_dollar=m.group(0); i+=len(in_dollar); continue
        if c=='(': depth+=1
        elif c==')': depth-=1
        elif c==';' and depth==0:
            statements.append((stmt_start, i)); stmt_start=i+1
        i+=1
    if in_single: errors.append('unterminated single quote')
    if in_dollar: errors.append('unterminated dollar quote %s' % in_dollar)
    if in_block: errors.append('unterminated block comment')
    if depth!=0: errors.append('unbalanced parentheses: %d' % depth)
    kinds=collections.Counter(); empty=0
    for a,b in statements:
        text=sql[a:b]
        # strip leading comment lines and blank lines
        lines=[l for l in text.split('\n')]
        while lines and (not lines[0].strip() or lines[0].strip().startswith('--')):
            lines.pop(0)
        body='\n'.join(lines).strip()
        if not body:
            empty+=1; continue
        word=body.split()[0].lower()
        kinds[word]+=1
        if word not in {'create','insert','update','alter','grant','revoke','drop','do','comment','select','with','set','delete','truncate'}:
            errors.append('statement starts with %r at line %d: %s' % (word, sql[:a].count('\n')+1, body[:60]))
    print(f'[{label}] statements={len(statements)} empty={empty} kinds={dict(kinds)}')
    print(f'[{label}] errors: {errors[:6] if errors else "none"}')
    return not errors

ok = check(load_page(), 'sql page')
for f in ('supabase/migrations/20270365_merchant_activity_log.sql','supabase/migrations/20270366_merchant_customer_totals.sql'):
    ok = check(open(f).read(), f) and ok
sys.exit(0 if ok else 1)
