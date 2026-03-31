import json
import os
import boto3
import psycopg2
import uuid

def handler(event, context):
    db_host = os.environ['DB_HOST']
    db_name = os.environ['DB_NAME']
    master_ssm_user_arn = os.environ['MASTER_SSM_USER_ARN']
    master_ssm_pass_arn = os.environ['MASTER_SSM_PASS_ARN']
    app_user_ssm_pass_arn = os.environ.get('APP_USER_SSM_PASS_ARN', '')
    users = json.loads(os.environ['DB_USERS'])

    ssm_client = boto3.client('ssm')

    master_user = ssm_client.get_parameter(Name=master_ssm_user_arn, WithDecryption=True)['Parameter']['Value']
    master_pass = ssm_client.get_parameter(Name=master_ssm_pass_arn, WithDecryption=True)['Parameter']['Value']

    conn = psycopg2.connect(
        host=db_host,
        dbname=db_name,
        user=master_user,
        password=master_pass,
        port=5432
    )
    cur = conn.cursor()

    created_users = {}

    for user_name in users:
        cur.execute(f"SELECT 1 FROM pg_roles WHERE rolname = '{user_name}';")
        exists = cur.fetchone() is not None

        if not exists:
            if user_name == 'app_user' and app_user_ssm_pass_arn:
                password = ssm_client.get_parameter(Name=app_user_ssm_pass_arn, WithDecryption=True)['Parameter']['Value']
            else:
                password = str(uuid.uuid4()).replace('-', '')[:22]
    
            cur.execute(f"""
                CREATE ROLE {user_name} WITH LOGIN PASSWORD '{password}';
            """)
            created_users[user_name] = password
            print(f"Created: {user_name}")
        else:
            print(f"Exists: {user_name}, applying privileges only")
        
        print("DEBUG: GRANT PRIVILEGES TO USERS")
        cur.execute(f"GRANT ALL PRIVILEGES ON DATABASE {db_name} TO {user_name};")
        cur.execute(f"GRANT USAGE, CREATE ON SCHEMA public TO {user_name};")
        cur.execute(f"GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO {user_name};")
        cur.execute(f"GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO {user_name};")
        
        cur.execute(f"""
            ALTER DEFAULT PRIVILEGES IN SCHEMA public
            GRANT ALL PRIVILEGES ON TABLES TO {user_name};
        """)
        cur.execute(f"""
            ALTER DEFAULT PRIVILEGES IN SCHEMA public
            GRANT ALL PRIVILEGES ON SEQUENCES TO {user_name};
        """)
        print("DEBUG: PRIVILEGES WERE GRANTED")

    conn.commit()
    cur.close()
    conn.close()

    print(f"Processed users: {json.dumps(created_users)}")
    return {'status': 'Success', 'created_users': created_users}