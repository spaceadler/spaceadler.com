+++
date = '{{ now.UTC.Format "2006-01-02T15:04:05Z" }}'
draft = true
title = '{{ replace .File.ContentBaseName "-" " " | title }}'
summary = ""
# The first tag is the entry type, and it is the only decision a new entry
# needs: Mission (a finished project, written up), RFC (a design still being
# decided) or Note (everything else). Topic tags follow it.
tags = ["Note"]
+++
