"""Offline checks for the distributed models, documentation and numerical results.

Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
Run with Python 3 from any directory. No MATLAB installation is needed for these checks.
"""

import csv
import json
import math
import re
import xml.etree.ElementTree as ET
from pathlib import Path
from urllib.parse import unquote, urlsplit
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
CONTROLLERS = {
    'engineSpeed': 5, 'fanControl': 12, 'seatBeltWarning': 5,
    'laneSteering': 6, 'cruiseControl': 9, 'displayLogic': 7,
    'wiperControl': 47, 'rainWiper': 6, 'wheelSpeed': 16,
    'interiorLight': 8, 'clusterSpeed': 6, 'vehicleStep': 50,
}


def require(condition, detail):
    if not condition:
        raise AssertionError(detail)


def check_docs():
    count = 0
    for doc in ROOT.rglob('*.md'):
        if set(doc.relative_to(ROOT).parts) & {'.git', 'build', '.venv', 'slprj'}:
            continue
        for link in re.findall(r'\]\(([^)]+)\)', doc.read_text(encoding='utf-8')):
            parsed = urlsplit(link)
            if parsed.scheme or not parsed.path:
                continue
            target = (doc.parent / unquote(parsed.path)).resolve()
            require((ROOT in target.parents or target == ROOT) and target.exists(),
                    f'Broken relative link in {doc.name} -> {link}')
            count += 1
    print(f'PASS  {count} local Markdown links')


def check_models():
    controllers = set()
    originals = 0
    mpc = 0
    for folder in ('automotive', 'modeling'):
        for path in (ROOT / folder).rglob('*'):
            if path.suffix not in {'.slx', '.slreqx', '.slmx', '.sldd'}:
                continue
            with ZipFile(path) as package:
                require(package.testzip() is None, f'Corrupt archive in {path}')
                scripts = []
                for item in package.namelist():
                    if item.endswith(('.xml', '.rels')):
                        tree = ET.fromstring(package.read(item))
                        if item.startswith('simulink/stateflow/chart_'):
                            scripts.extend((s.text or '').strip() for s in
                                           tree.findall(".//P[@Name='script']"))
                if path.suffix != '.slx':
                    continue
                require('simulink/systems/system_root.xml' in package.namelist(), path)
                if not path.stem.startswith('Garage_'):
                    originals += 1
                    continue
                require('simulink/modelWorkspace.mxarray' in package.namelist(), path)
                name = path.stem[len('Garage_'):]
                if name == 'HighwayMPC':
                    mpc += 1
                    continue
                source = path.with_name(name + '.m').read_text(encoding='utf-8').strip()
                require(source in scripts, f'Embedded code differs from {name}.m')
                require(name not in controllers, f'Duplicate controller {name}')
                controllers.add(name)
    require(controllers == set(CONTROLLERS), controllers ^ set(CONTROLLERS))
    require((originals, mpc) == (28, 1), (originals, mpc))
    interfaces = list((ROOT / 'modeling/autosar').rglob('*.arxml'))
    periods = [float(node.text) for p in interfaces
               for node in ET.parse(p).findall('.//{*}TIMING-EVENT/{*}PERIOD')]
    require(len(interfaces) == 6 and periods == [0.2, 0.2], periods)
    print('PASS  12 embedded functions, highway MPC, 28 originals and 6 AUTOSAR files')


def read_trace(name):
    with (ROOT / 'results/traces' / (name + '.csv')).open(encoding='utf-8-sig', newline='') as f:
        rows = [{key: float(value) for key, value in row.items()} for row in csv.DictReader(f)]
    require(rows and all(math.isfinite(v) for row in rows for v in row.values()), name)
    times = [r['time_s'] for r in rows]
    require(times == sorted(times), f'Nonmonotonic times in {name}')
    if name != 'highwayMPC':
        require(len(set(times)) == len(times), f'Repeated times in {name}')
    return rows


def check_data():
    rows = {name: read_trace(name) for name in CONTROLLERS}
    for name, count in CONTROLLERS.items():
        require(len(rows[name]) == count, name)
    for key, expected_starts, expected_on in [('FanOn', 2, 8), ('Baseline', 4, 4)]:
        states = [0] + [r[key] for r in rows['fanControl']]
        starts = sum(a == 0 and b == 1 for a, b in zip(states, states[1:]))
        require((starts, sum(states)) == (expected_starts, expected_on), key)

    masks = set()
    for r in rows['wheelSpeed']:
        bits = tuple(r['ok' + s] for s in ('FL', 'FR', 'RL', 'RR'))
        require(set(bits) <= {0, 1} and sum(bits) == r['Count'], bits)
        masks.add(bits)
        valid = sum(bits) >= 2
        expected = sum(b * v for b, v in zip(bits, (30, 36, 42, 48))) / sum(bits) if valid else 0
        require(r['Valid'] == valid and r['SpeedKph'] == expected, bits)
    require(len(masks) == 16, masks)

    motor = read_trace('motorEnergy')
    total = sum((b['time_s'] - a['time_s']) * (a['power_kW'] + b['power_kW']) / 2
                for a, b in zip(motor, motor[1:]))
    require(total == motor[-1]['energy_kJ'] == 107, total)
    battery = read_trace('batterySOC')
    require(math.isclose(battery[-1]['exact_pct'], 72.55519998), 'battery endpoint')
    errors = [max(abs(r[col] - r['exact_pct']) for r in battery)
              for col in ('Euler_pct', 'Heun_pct', 'RK4_pct', 'ode45_pct')]
    require(errors[0] > errors[1] > errors[2] > errors[3] and errors[3] < 1e-8, errors)
    lane = read_trace('laneChange')
    rms = math.sqrt(sum(r['offset_m'] ** 2 for r in lane) / len(lane))
    require(len(lane) == 201 and round(rms * 1000, 2) == 6.44, rms)
    highway = read_trace('highwayMPC')
    require(len(highway) == 730 and highway[0]['time_s'] == 0.3
            and round(highway[-1]['time_s'], 4) == 6.4859, 'MPC active interval')
    peak = max(abs(r['lateral_deviation_m']) for r in highway)
    require(round(peak * 1000, 2) == 8.11, peak)
    print(f'PASS  {sum(CONTROLLERS.values())} controller samples and four study traces')


def check_notebooks():
    total = 0
    for path in (ROOT / 'T.H.DEGGENDORF').rglob('*.ipynb'):
        if '.ipynb_checkpoints' in path.parts or '.venv' in path.parts:
            continue
        cells = json.loads(path.read_text(encoding='utf-8'))['cells']
        code = [c for c in cells if c['cell_type'] == 'code']
        for index, cell in enumerate(code, 1):
            require(cell['execution_count'] == index, path)
            require(all(o['output_type'] != 'error' for o in cell['outputs']), path)
            compile(''.join(cell['source']), str(path), 'exec')
        require(any(c['outputs'] for c in code), path)
        total += len(code)
    require(total == 10, total)
    print('PASS  10 notebook code cells and saved execution records')


if __name__ == '__main__':
    check_docs()
    check_models()
    check_data()
    check_notebooks()
