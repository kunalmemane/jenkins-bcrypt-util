SPRING_CRYPTO_VERSION := 6.5.8
SPRING_JCL_VERSION   := 6.2.3

SPRING_CRYPTO_JAR := spring-security-crypto-$(SPRING_CRYPTO_VERSION).jar
SPRING_JCL_JAR    := spring-jcl-$(SPRING_JCL_VERSION).jar
DEPS_CP           := $(SPRING_CRYPTO_JAR):$(SPRING_JCL_JAR)

MAVEN_BASE := https://repo1.maven.org/maven2

SRC_DIR   := com/redhat/openshift
SOURCES   := $(wildcard $(SRC_DIR)/*.java)
CLASSES   := $(SOURCES:.java=.class)
JAR_NAME  := password-encoder.jar
MANIFEST  := MANIFEST.MF

.PHONY: all deps compile jar clean encode check

all: jar

# --- Dependencies -----------------------------------------------------------

deps: $(SPRING_CRYPTO_JAR) $(SPRING_JCL_JAR)

$(SPRING_CRYPTO_JAR):
	curl -LO $(MAVEN_BASE)/org/springframework/security/spring-security-crypto/$(SPRING_CRYPTO_VERSION)/$@

$(SPRING_JCL_JAR):
	curl -LO $(MAVEN_BASE)/org/springframework/spring-jcl/$(SPRING_JCL_VERSION)/$@

# --- Build ------------------------------------------------------------------

compile: deps $(CLASSES)

$(SRC_DIR)/%.class: $(SRC_DIR)/%.java $(SPRING_CRYPTO_JAR) $(SPRING_JCL_JAR)
	javac -cp $(DEPS_CP) $<

$(MANIFEST):
	echo "Main-Class: com.redhat.openshift.PasswordEncoder" > $@

jar: compile $(MANIFEST)
	jar cfm $(JAR_NAME) $(MANIFEST) $(SRC_DIR)/*.class

# --- Run helpers (usage: make encode PASS=mypassword) -----------------------

encode: jar
	java -cp $(DEPS_CP):$(JAR_NAME) com.redhat.openshift.PasswordEncoder "$(PASS)"

check: jar
	java -cp $(DEPS_CP):$(JAR_NAME) com.redhat.openshift.PasswordChecker "$(PASS)" "$(HASH)"

# --- Cleanup ----------------------------------------------------------------

clean:
	rm -f $(SRC_DIR)/*.class $(JAR_NAME) $(MANIFEST) $(SPRING_CRYPTO_JAR) $(SPRING_JCL_JAR)
