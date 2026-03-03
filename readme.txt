Disk Imagery

Copyright (c) 2001 - Sedat "SSG" Kapanoglu



WHAT
====
Disk Imagery is a simple command-line tool that I've coded when I was in
desperate need of making disk image of a Win98 startup floppy. I've coded this
one to support all volumes in an Win32 environment. So practically you should be
able to make CD-ROM or DVD images.

Since Disk Imagery uses overlapped I/O to maximize data thruput during imaging
session you should also get maximum transfer rates, fastest benchmarks, perfect
coding notes etc etc :) However I have no idea if Win98 supports overlapped I/O
on disks. Please report me if it doesn't.


BUGS
====
This code piece has been coded in a couple of hours (including option parser
:P), so there may be some bugs around especially on non-W2K systems. Bug reports
are greatly appreciated. I don't plan to add features to this software though.


USAGE (aha this one's from the code)
=====
Disk Imagery v1.01 - Copyright (c) SSG 2001 - http://ssg.sourtimes.org

Usage: di [options] [drive] output_file

Options:

  -w  Allow writes to disk during getting image. May cause the image
      to be inconsistent. Might be needed to get hard disk images.
  -n  No progress (show no progress indicator) (a bit faster)
  -d  Do not try to determine disk size (enables -n)
      (required for Win32 devices)
  -o  Turn off overlapped I/O. (Required for Win9x)
  -p  Prompt on read errors for retry options
  -i  Ignore read errors (disables -p and -d)
  -h or -? Show this help screen

If drive is not specified, A: is assumed

You can specify Win32 device names like PhysicalDrive0, Tape0
as well as standard drive letters

FREEWARE
========
Disk Imagery is freeware. That means you don't have to pay anything to use it as
long as you keep the copyright and the distribute the package intact. Sending me
thankful letters is allowed.


CONTACT
=======
E-mail:
  ssg@null.net
  ssg@sourtimes.org

Web:
  http://ssg.sourtimes.org