import { SQL, env, type TLSOptions } from "bun";

const tlsOptions: boolean | TLSOptions = env.DB_USE_TLS == "true" ? {
    ca: Bun.file(env.DB_TLS_CA_PATH || "ssl/ca.crt"),
    cert: Bun.file(env.DB_TLS_CERT_PATH || "ssl/client.crt"),
    key: Bun.file(env.DB_TLS_KEY_PATH || "ssl/client.key"),
    rejectUnauthorized: env.DB_TLS_REJECT_UNAUTHORIZED == "true",
}: false;

const db = new SQL({
    hostname: env.DB_HOST,
    port: env.DB_PORT,
    username: env.DB_USER,
    password: env.DB_PASSWORD,
    database: env.DB_NAME,
    tls: tlsOptions
})

db.connect().then(() => {
    console.log("Connected to the database with SSL/TLS");
}).catch((error) => {
    console.error("Failed to connect to the database:", error);
});
