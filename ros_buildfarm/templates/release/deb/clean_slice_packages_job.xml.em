<project>
  <actions/>
  <description>Generated at @ESCAPE(now_str) from template '@ESCAPE(template_name)'</description>
  <keepDependencies>false</keepDependencies>
  <properties>
@(SNIPPET('property_log-rotator', days_to_keep=30, num_to_keep=100))@
  </properties>
@(SNIPPET('scm_null'))@
  <assignedNode>building_repository</assignedNode>
  <canRoam>false</canRoam>
  <disabled>@('true' if vars().get('disabled') else 'false')</disabled>
  <blockBuildWhenDownstreamBuilding>false</blockBuildWhenDownstreamBuilding>
  <blockBuildWhenUpstreamBuilding>false</blockBuildWhenUpstreamBuilding>
  <triggers/>
  <concurrentBuild>false</concurrentBuild>
  <builders>
@(SNIPPET(
    'builder_shell',
    script='\n'.join([
        'set -e',
        'echo "# BEGIN SECTION: Clean slice packages from building and testing"',
        "python3 -u - <<'PY'",
        'import configparser, glob, os, shutil, subprocess, sys',
        "ini_path = os.environ.get('REPREPRO_UPDATER_INI', '/home/jenkins-agent/.buildfarm/reprepro-updater.ini')",
        'ini = configparser.ConfigParser()',
        'ini.read(ini_path)',
        "building = ini.get('ubuntu_building', 'repository_path', fallback='/var/repos/ubuntu/building')",
        "testing = ini.get('ubuntu_testing', 'repository_path', fallback='/var/repos/ubuntu/testing')",
        'suite = %r' % (os_code_name,),
        'pkgs = %r' % (list(debian_pkg_names),),
        'for repo_path in (building, testing):',
        '    if pkgs and os.path.isdir(repo_path):',
        "        print(f'+ reprepro -b {repo_path} --waitforlock 60 removesrcs {suite} ' + ' '.join(pkgs), flush=True)",
        "        proc = subprocess.run(['reprepro', '-b', repo_path, '--waitforlock', '60', 'removesrcs', suite, *pkgs], capture_output=True, text=True)",
        '        sys.stdout.write(proc.stdout)',
        '        sys.stderr.write(proc.stderr)',
        '        err_lines = [ln for ln in proc.stderr.splitlines() if ln.strip()]',
        "        if proc.returncode != 0 and (not err_lines or not all('Not removed as not found' in ln or 'Nothing to do' in ln for ln in err_lines)):",
        '            sys.exit(proc.returncode if proc.returncode > 0 else 1)',
        "queue_dir = f'{building}/queue/{suite}'  # /var/repos/ubuntu/building/queue/<os_code_name>",
        "for pat in ('Lsrc_poc_*', 'Lbin_poc_*', 'Lrel_poc_*'):",
        '    for path in sorted(glob.glob(os.path.join(queue_dir, pat))):',
        '        if os.path.isdir(path) and not os.path.islink(path):',
        '            shutil.rmtree(path)',
        'PY',
        'echo "# END SECTION"',
    ]),
))@
  </builders>
  <publishers/>
  <buildWrappers>
@(SNIPPET('build-wrapper_timestamper'))@
  </buildWrappers>
</project>
