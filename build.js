'use strict';
const esbuild=require('esbuild');
const path=require('path'),root=__dirname,out=path.join(root,'public','assets','neon-client.bundle.js');
require('fs').mkdirSync(path.dirname(out),{recursive:true});
esbuild.buildSync({absWorkingDir:root,entryPoints:['./neon-client.js'],bundle:true,format:'iife',target:['es2020'],outfile:out});
