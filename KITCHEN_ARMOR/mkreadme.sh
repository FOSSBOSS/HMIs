#!/bin/bash
echo "## KA-22PCAPAIO3 internals" > readme.md
for i in imgs/*
do
echo -e "<img src=\"$i\">\n" >> readme.md
done
cat readme.md
