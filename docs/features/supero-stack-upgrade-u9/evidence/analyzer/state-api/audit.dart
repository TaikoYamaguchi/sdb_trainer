import 'dart:convert';
import 'dart:io';
import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';

class Audit extends RecursiveAstVisitor<void> {
 final ResolvedUnitResult unit;
 final String file;
 final List factories, refs;
 Audit(this.unit, this.file, this.factories, this.refs);
 @override
 void visitMethodDeclaration(MethodDeclaration n) {
   if (n.name.lexeme=='createState') {
    final m=n.declaredFragment!.element as MethodElement;
    final state=m.returnType.element as ClassElement;
    final owner=m.enclosingElement!.displayName;
    final members=[...state.fields,...state.methods,...state.getters,...state.setters]
       .where((e)=>!e.isPrivate).map((e)=>e.displayName).toSet().toList()..sort();
    factories.add({'file':file, 'line':unit.lineInfo.getLocation(n.offset).lineNumber,
       'widget':owner,'state':state.displayName,'body':n.body.toSource(),
       'parent':state.supertype?.getDisplayString(),'mixins':state.mixins.map((e)=>e.getDisplayString()).toList(),
       'public':members,'type':m.type.getDisplayString()});
   }
   super.visitMethodDeclaration(n);
 }
 @override
 void visitSimpleIdentifier(SimpleIdentifier n){
  if(n.name=='createState') refs.add([file,n.offset,n.parent.runtimeType.toString(),n.element?.displayName]);
  super.visitSimpleIdentifier(n);
 }
}
Future<void> main(List<String> a) async {
 final root=a[0], contexts=AnalysisContextCollection(includedPaths:[a[0]],sdkPath:a[3]);
 final factories=[],refs=[],names=[],files=[];
 final rows=jsonDecode(File(a[1]).readAsStringSync()) as List;
 for(final dir in ['lib','test']) {
  for(final entry in Directory('$root/$dir').listSync(recursive:true).whereType<File>()){
   if(!entry.path.endsWith('.dart'))continue;
   final f=entry.path.substring(root.length+1);
   final u=await contexts.contextFor(entry.path).currentSession.getResolvedUnit(entry.path) as ResolvedUnitResult;
   files.add(f);
   u.unit.accept(Audit(u,f,factories,refs));
   for(final row in rows.where((r)=>r[0]==f && ['non_constant_identifier_names','camel_case_types','constant_identifier_names'].contains(r[4]))){
    final offset=u.lineInfo.getOffsetOfLine(row[1]-1)+row[2] as int;
    final n=u.unit.nodeCovering(offset:offset-1,length:1)!;
    names.add([f,row[1],n.runtimeType.toString(),n.thisOrAncestorOfType<ClassDeclaration>()?.declaredFragment?.element.displayName,n.thisOrAncestorOfType<FunctionBody>()!=null]);
   }
  }
 }
 factories.sort((a,b)=>a['file'].compareTo(b['file']));
 names.sort((a,b)=>a.first.compareTo(b.first));
 files.sort();
 File(a[2]).writeAsStringSync(JsonEncoder.withIndent('  ').convert({'files':files,'factories':factories,'references':refs,'names':names}));
 await contexts.dispose();
}
