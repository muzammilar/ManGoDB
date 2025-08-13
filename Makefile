COMMIT := $(shell /usr/bin/git describe --always)
DATE := $(shell /bin/date -u +"%Y-%m-%d-%H:%M")
DISTRO := $(shell lsb_release -cs)

export GOPRIVATE:=

# programs created by this Makefile
WEBAPP=build/mangoserver
APPCLIENT=build/mangocli

# Internal variables
TEST_FLAG :=
BUILD_FLAG :=

# Version check
ifdef CI_COMMIT_TAG
CI_COMMIT_TAG := $(CI_COMMIT_TAG)
else
CI_COMMIT_TAG := 0.0.1rc1
endif


.PHONY: all clean modtidy  format test-unit test-integration benchmark-unit benchmark-integration
# By default, make starts with the first target (not targets whose names start with ‘.’
# unless they also contain one or more ‘/’). This is called the default goal.
default: clean modtidy format test ${WEBAPP} ${APPCLIENT}

# all target s the dependencies and then runs the default target
all: default

modinit:
	go mod init mangodb

clean:
	-rm -f ${WEBAPP}

${WEBAPP}:
	GOPRIVATE=$(GOPRIVATE) go build ${BUILD_FLAG} -ldflags "-X main.commit=${COMMIT} -X main.date=${DATE} -X main.version=${CI_COMMIT_TAG}" -o ${WEBAPP} ./cmd/mangoweb/mangoweb.go

${APPCLIENT}:
	GOPRIVATE=$(GOPRIVATE) go build ${BUILD_FLAG} -ldflags "-X main.commit=${COMMIT} -X main.date=${DATE} -X main.version=${CI_COMMIT_TAG}" -o ${APPCLIENT} ./cmd/mangoclient/mangoclient.go

# tidy up go.mod and go.sum files
modtidy:
	GOPRIVATE=$(GOPRIVATE) go mod download
	GOPRIVATE=$(GOPRIVATE) go mod tidy

lint:
	golint ./...

# format code according to go standards
format: formatcheck
	gofmt -l -s -w .

# show gofmt diff instead of writing
formatcheck:
	gofmt -l -d -s .

# validate formatings
formatvalidate: formatcheck format
	echo "Checking for uncommited changes (using git) after running go formatter."
	echo "Uncommited changes (i.e. autod code may be different from the checked in code):"
	git --no-pager diff --color --exit-code

test: test-unit test-integration benchmark-unit benchmark-integration

test-unit:
#	go test $(TEST_FLAG) -race ./...
#	mockery
	go test ${TEST_FLAG} --tags=test_unit -cpu 1 -benchmem -benchtime 10000x -bench=. ./...

benchmark-unit:
	go test ${TEST_FLAG} --tags=test_unit -cpu 1 -benchmem -benchtime 10000x -bench=. ./...

test-integration:
	go test ${TEST_FLAG} --tags=test_integration -cpu 1 -benchmem -benchtime 10000x -bench=. ./...

benchmark-integration:
	go test ${TEST_FLAG} --tags=test_integration -cpu 1 -benchmem -benchtime 10000x -bench=. ./...

install: ${WEBAPP}
	install -v -d $(DESTDIR)$(PATH_PKG_BIN)
	install -v -d $(DESTDIR)$(PATH_PKG_BIN)/bin
	install -v -m 750 ${WEBAPP} $(DESTDIR)$(PATH_PKG_BIN)/bin
# configs directory
	install -v -d $(DESTDIR)$(PATH_PKG_CONF)

# Do not remove configurations and logs and the user
# This is because we might be installing a new version soon
uninstall:
	-rm -f $(DESTDIR)$(prefix)/bin/*
