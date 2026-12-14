#
# mdadm - manage Linux "md" devices aka RAID arrays.
#
# Copyright (C) 2001-2002 Neil Brown <neilb@cse.unsw.edu.au>
# Copyright (C) 2013 Neil Brown <neilb@suse.de>
#
#
#    This program is free software; you can redistribute it and/or modify
#    it under the terms of the GNU General Public License as published by
#    the Free Software Foundation; either version 2 of the License, or
#    (at your option) any later version.
#
#    This program is distributed in the hope that it will be useful,
#    but WITHOUT ANY WARRANTY; without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#    GNU General Public License for more details.
#
#    You should have received a copy of the GNU General Public License
#    along with this program; if not, write to the Free Software
#    Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
#
#    Author: Neil Brown
#    Email: <neilb@cse.unsw.edu.au>
#    Paper: Neil Brown
#           School of Computer Science and Engineering
#           The University of New South Wales
#           Sydney, 2052
#           Australia
#

include make.tmpl

# Directories that have something to build.
SUBDIRS = src udev systemd man misc
# tests has no build step, but clean descends into it as well.
CLEAN_SUBDIRS = $(SUBDIRS) tests

ALL_TARGETS = $(addprefix all-,$(SUBDIRS))
CLEAN_TARGETS = $(addprefix clean-,$(CLEAN_SUBDIRS))

.PHONY: all man check_rundir everything everything-test \
	install install-static install-man install-udev install-systemd install-bin install-testsuite \
	uninstall uninstall-udev test clean dist testdist udev-rules FORCE \
	mdadm mdmon swap_super raid6check mdadm.Os mdadm.O2 mdmon.O2 \
	$(ALL_TARGETS) $(CLEAN_TARGETS)

all : $(ALL_TARGETS)

# Ordered after all-man so that a parallel "make everything" does not run
# two sub-makes in man/ at the same time.
man: all-man
	$(MAKE) -C man/ man

$(ALL_TARGETS):
	$(MAKE) -C $(@:all-%=%) all

udev-rules:
	$(MAKE) -C udev all

check_rundir:
	$(MAKE) -C src check_rundir

everything: all man
	$(MAKE) -C src everything

everything-test: all man
	$(MAKE) -C src everything-test

mdadm mdmon swap_super raid6check mdadm.Os mdadm.O2 mdmon.O2:
	$(MAKE) -C src $@

install : install-bin install-man install-udev

# Wait for the directory build first so that the build and the install
# from a directory do not run at the same time when a parallel
# "make all install-..." asks for both.
install-man: all-man
	$(MAKE) -C man install

install-udev: all-udev
	$(MAKE) -C udev install

install-systemd: all-systemd all-misc
	$(MAKE) -C systemd install
	$(MAKE) -C misc install-mdcheck

install-bin: all-src
	$(MAKE) -C src install-bin

install-testsuite: all-src all-misc
	$(MAKE) -C src install-testsuite
	$(MAKE) -C tests install
	$(MAKE) -C misc install-testsuite

uninstall: uninstall-udev
	$(MAKE) -C src uninstall
	$(MAKE) -C man uninstall
	$(MAKE) -C systemd uninstall
	$(MAKE) -C misc uninstall-mdcheck
	$(MAKE) -C misc uninstall-testsuite
	$(MAKE) -C tests uninstall

uninstall-udev:
	$(MAKE) -C udev uninstall

test:
	$(MAKE) -C src test
	@echo "Please run './test' as root"

clean : $(CLEAN_TARGETS)
	rm -f core *.orig *.porig *.rej *.alt merge_file_* init.cpio.gz
	rm -rf cov-int

$(CLEAN_TARGETS):
	$(MAKE) -C $(@:clean-%=%) clean

dist : clean
	./makedist

testdist : everything-test clean
	./makedist test

TAGS :
	etags src/*.h src/*.c

DISTRO_MAKEFILE := $(wildcard distropkg/Makefile)
ifdef DISTRO_MAKEFILE
include $(DISTRO_MAKEFILE)
endif
