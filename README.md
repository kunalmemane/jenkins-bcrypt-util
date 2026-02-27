# jenkins-bcrypt-util

Utility for encoding and verifying bcrypt passwords used in OpenShift Jenkins deployments. Uses Spring Security's `BCryptPasswordEncoder`, which replaced the `jbcrypt` library removed in [Jenkins 2.509+](https://www.jenkins.io/changelog/2.509/). The output format (`$2a$10$...`) is identical and backward-compatible with hashes produced by the old library.

## Classes

| Class | Description |
|---|---|
| `PasswordEncoder` | Accepts a plaintext password and prints its bcrypt hash. |
| `PasswordChecker` | Compares a plaintext password against a bcrypt hash. Exits `0` on match, `1` on mismatch. |

## Prerequisites

- Java 11 or later (JDK)
- Spring Security Crypto and its transitive dependency `spring-jcl` — download both from Maven Central:

```bash
curl -LO https://repo1.maven.org/maven2/org/springframework/security/spring-security-crypto/6.5.8/spring-security-crypto-6.5.8.jar
curl -LO https://repo1.maven.org/maven2/org/springframework/spring-jcl/6.2.3/spring-jcl-6.2.3.jar
```

> Adjust versions as needed. `spring-jcl` provides the commons-logging bridge required by Spring Security at runtime.

## Building & Usage with Make

A `Makefile` is provided to automate dependency download, compilation, and JAR creation.

### Build

```bash
make          # downloads deps (if needed), compiles, and builds the JAR
```

### Targets

| Target | Description |
|---|---|
| `make deps` | Download dependency JARs from Maven Central. |
| `make compile` | Compile the Java sources. |
| `make jar` | Build `password-encoder.jar` (default target). |
| `make clean` | Remove compiled classes, the JAR, the manifest, and dependency JARs. |

### Encode a password

```bash
make encode PASS=mypassword
```

### Check a password against a hash

```bash
make check PASS=mypassword HASH='$2a$10$aBcD...'
```

- **Exit 0** — password matches the hash.
- **Exit 1** — mismatch; prints a warning that Jenkins configuration must be updated.

---

## Building & Usage without Make

### Compile

```bash
javac -cp spring-security-crypto-6.5.8.jar:spring-jcl-6.2.3.jar com/redhat/openshift/*.java
```

### Create the JAR

```bash
jar cf password-encoder.jar com/redhat/openshift/*.class
```

### Encode a password

```bash
java -cp spring-security-crypto-6.5.8.jar:spring-jcl-6.2.3.jar:password-encoder.jar \
  com.redhat.openshift.PasswordEncoder "mypassword"
```

Output:

```
$2a$10$aBcDeFgHiJkLmNoPqRsTuVwXyZ012345678901234567890123
```

### Check a password against a hash

```bash
java -cp spring-security-crypto-6.5.8.jar:spring-jcl-6.2.3.jar:password-encoder.jar \
  com.redhat.openshift.PasswordChecker "mypassword" '$2a$10$aBcD...'
```

- **Exit 0** — password matches the hash.
- **Exit 1** — mismatch; prints a warning that Jenkins configuration must be updated.

> On Windows, replace `:` with `;` in the classpath.
