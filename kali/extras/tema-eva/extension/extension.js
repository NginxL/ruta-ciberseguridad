// Eva-Comando: barra superior y widgets de escritorio.
//
//  - Izquierda de la barra: un botón por escritorio («01 DEV», «02 WEB»…), con el activo resaltado.
//  - Derecha de la barra: indicadores con menú (información y acciones).
//  - Escritorio: tarjetas distintas según el escritorio activo.
//
// Esta extensión solo dibuja. Qué se muestra lo decide datos.py, que se ejecuta cada
// 30 segundos y devuelve JSON; cambiar ese archivo no requiere reiniciar la sesión.

import GObject from 'gi://GObject';
import St from 'gi://St';
import Clutter from 'gi://Clutter';
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import Meta from 'gi://Meta';

import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import * as PanelMenu from 'resource:///org/gnome/shell/ui/panelMenu.js';
import * as PopupMenu from 'resource:///org/gnome/shell/ui/popupMenu.js';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

const INTERVALO_SEGUNDOS = 30;
const ESTADOS = ['bien', 'mal', 'aviso', 'sin-dato'];
const MARGEN_DERECHO = 96;
const MARGEN_SUPERIOR = 190;

const Indicador = GObject.registerClass(
class EvaIndicador extends PanelMenu.Button {
    _init(nombre, alEjecutar) {
        super._init(0.5, nombre, false);
        this._alEjecutar = alEjecutar;
        this._firma = '';

        const caja = new St.BoxLayout({style_class: 'eva-indicador', y_align: Clutter.ActorAlign.CENTER});
        this._luz = new St.Widget({style_class: 'eva-luz sin-dato', y_align: Clutter.ActorAlign.CENTER});
        this._etiqueta = new St.Label({text: nombre, style_class: 'eva-texto', y_align: Clutter.ActorAlign.CENTER});
        caja.add_child(this._luz);
        caja.add_child(this._etiqueta);
        this.add_child(caja);
    }

    actualizar(dato) {
        this._etiqueta.set_text(dato.texto ?? '');
        for (const c of ESTADOS)
            this._luz.remove_style_class_name(c);
        this._luz.add_style_class_name(ESTADOS.includes(dato.estado) ? dato.estado : 'sin-dato');

        // El menú se rehace solo si cambió y no está abierto (para no cerrárselo a quien lo mira).
        const firma = JSON.stringify(dato.menu ?? []);
        if (firma === this._firma || this.menu.isOpen)
            return;
        this._firma = firma;
        this.menu.removeAll();

        for (const m of dato.menu ?? []) {
            if (m.tipo === 'sep') {
                this.menu.addMenuItem(new PopupMenu.PopupSeparatorMenuItem());
            } else if (m.tipo === 'titulo') {
                const item = new PopupMenu.PopupMenuItem(m.texto ?? '', {reactive: false});
                item.add_style_class_name('eva-menu-titulo');
                this.menu.addMenuItem(item);
            } else if (m.tipo === 'info') {
                const item = new PopupMenu.PopupMenuItem(m.izq ?? '', {reactive: false});
                item.add_style_class_name('eva-menu-info');
                item.add_child(new St.Label({
                    text: m.der ?? '',
                    style_class: `eva-menu-valor ${ESTADOS.includes(m.estado) ? m.estado : ''}`,
                    x_expand: true,
                    x_align: Clutter.ActorAlign.END,
                    y_align: Clutter.ActorAlign.CENTER,
                }));
                this.menu.addMenuItem(item);
            } else if (m.tipo === 'accion' && Array.isArray(m.comando)) {
                const item = new PopupMenu.PopupMenuItem(m.texto ?? '');
                item.add_style_class_name('eva-menu-accion');
                item.connect('activate', () => this._alEjecutar(m.comando));
                this.menu.addMenuItem(item);
            }
        }
    }
});

export default class EvaBarra extends Extension {
    enable() {
        this._wm = global.workspace_manager;
        this._prefs = new Gio.Settings({schema_id: 'org.gnome.desktop.wm.preferences'});
        this._datos = {indicadores: [], widgets: {}};
        this._indicadores = new Map();
        this._consultando = false;

        // --- Escritorios, a la izquierda ---
        this._escritorios = new St.BoxLayout({
            style_class: 'eva-escritorios',
            y_align: Clutter.ActorAlign.CENTER,
        });
        const izquierda = Main.panel._leftBox;
        izquierda.insert_child_at_index(this._escritorios, Math.min(1, izquierda.get_n_children()));

        // --- Widgets: sobre el fondo de pantalla y debajo de todas las ventanas ---
        this._widgets = new St.BoxLayout({
            style_class: 'eva-widgets',
            orientation: Clutter.Orientation.VERTICAL,
        });
        this._grupoFondo = global.window_group?.get_children()
            .find(hijo => hijo instanceof Meta.BackgroundGroup) ?? null;
        if (this._grupoFondo) {
            this._grupoFondo.add_child(this._widgets);
            this._ubicarWidgets();
        }

        this._conexiones = [
            [this._wm, this._wm.connect('active-workspace-changed', () => {
                this._pintarActivo();
                this._pintarWidgets();
            })],
            [this._wm, this._wm.connect('notify::n-workspaces', () => this._armarEscritorios())],
            [this._prefs, this._prefs.connect('changed::workspace-names', () => this._armarEscritorios())],
            [Main.layoutManager, Main.layoutManager.connect('monitors-changed', () => this._ubicarWidgets())],
        ];

        this._armarEscritorios();
        this._refrescar();
        this._temporizador = GLib.timeout_add_seconds(GLib.PRIORITY_DEFAULT, INTERVALO_SEGUNDOS, () => {
            this._refrescar();
            return GLib.SOURCE_CONTINUE;
        });
    }

    disable() {
        if (this._temporizador) {
            GLib.source_remove(this._temporizador);
            this._temporizador = null;
        }
        if (this._pendiente) {
            GLib.source_remove(this._pendiente);
            this._pendiente = null;
        }
        for (const [objeto, id] of this._conexiones ?? [])
            objeto.disconnect(id);
        this._conexiones = null;

        for (const indicador of this._indicadores?.values() ?? [])
            indicador.destroy();
        this._indicadores = null;

        this._escritorios?.destroy();
        this._widgets?.destroy();
        this._escritorios = null;
        this._widgets = null;
        this._grupoFondo = null;
        this._datos = null;
        this._prefs = null;
        this._wm = null;
    }

    // ------------------------------------------------------------ escritorios
    _armarEscritorios() {
        if (!this._escritorios)
            return;
        this._escritorios.destroy_all_children();

        const nombres = this._prefs.get_strv('workspace-names');
        const cantidad = this._wm.get_n_workspaces();
        for (let i = 0; i < cantidad; i++) {
            const numero = String(i + 1).padStart(2, '0');
            const nombre = nombres[i] ? ` ${nombres[i].toUpperCase()}` : '';
            const boton = new St.Button({
                label: `${numero}${nombre}`,
                style_class: 'eva-escritorio',
                can_focus: true,
                track_hover: true,
                y_align: Clutter.ActorAlign.CENTER,
            });
            boton.connect('clicked', () => {
                const escritorio = this._wm.get_workspace_by_index(i);
                if (escritorio)
                    escritorio.activate(global.get_current_time());
            });
            this._escritorios.add_child(boton);
        }
        this._pintarActivo();
    }

    _pintarActivo() {
        if (!this._escritorios)
            return;
        const activo = this._wm.get_active_workspace_index();
        this._escritorios.get_children().forEach((boton, i) => {
            if (i === activo)
                boton.add_style_class_name('activo');
            else
                boton.remove_style_class_name('activo');
        });
    }

    // ------------------------------------------------------------------ datos
    _refrescar() {
        if (this._consultando || !this._datos)
            return;
        this._consultando = true;
        try {
            const proceso = Gio.Subprocess.new(['python3', `${this.path}/datos.py`],
                Gio.SubprocessFlags.STDOUT_PIPE | Gio.SubprocessFlags.STDERR_SILENCE);
            proceso.communicate_utf8_async(null, null, (p, resultado) => {
                this._consultando = false;
                if (!this._datos)       // la extensión se desactivó mientras tanto
                    return;
                try {
                    const [, salida] = p.communicate_utf8_finish(resultado);
                    const datos = JSON.parse(salida);
                    if (datos && typeof datos === 'object') {
                        this._datos = {indicadores: datos.indicadores ?? [], widgets: datos.widgets ?? {}};
                        this._pintarIndicadores();
                        this._pintarWidgets();
                    }
                } catch (e) {
                    console.error(`eva-comando: no pude leer los datos: ${e}`);
                }
            });
        } catch (e) {
            this._consultando = false;
            console.error(`eva-comando: no pude ejecutar datos.py: ${e}`);
        }
    }

    _ejecutar(comando) {
        try {
            Gio.Subprocess.new(comando, Gio.SubprocessFlags.NONE);
        } catch (e) {
            Main.notify('Eva-Comando', `No pude ejecutar: ${comando.join(' ')}`);
            return;
        }
        // Refresca poco después, para que el indicador refleje el cambio.
        if (this._pendiente)
            GLib.source_remove(this._pendiente);
        this._pendiente = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 2500, () => {
            this._pendiente = null;
            this._refrescar();
            return GLib.SOURCE_REMOVE;
        });
    }

    // ------------------------------------------------------------ indicadores
    _pintarIndicadores() {
        this._datos.indicadores.forEach((dato, i) => {
            if (!dato?.id)
                return;
            let indicador = this._indicadores.get(dato.id);
            if (!indicador) {
                indicador = new Indicador(dato.texto ?? dato.id, comando => this._ejecutar(comando));
                this._indicadores.set(dato.id, indicador);
                Main.panel.addToStatusArea(`eva-${dato.id}`, indicador, i, 'right');
            }
            indicador.actualizar(dato);
        });
    }

    // ---------------------------------------------------------------- widgets
    _ubicarWidgets() {
        if (!this._widgets || !this._grupoFondo)
            return;
        this._grupoFondo.set_child_above_sibling(this._widgets, null);
        const m = Main.layoutManager.primaryMonitor;
        if (!m)
            return;
        const [, ancho] = this._widgets.get_preferred_width(-1);
        this._widgets.set_position(m.x + m.width - ancho - MARGEN_DERECHO, m.y + MARGEN_SUPERIOR);
    }

    _pintarWidgets() {
        if (!this._widgets)
            return;
        this._widgets.destroy_all_children();

        const clave = String(this._wm.get_active_workspace_index() + 1);
        for (const widget of this._datos.widgets[clave] ?? []) {
            const tarjeta = new St.BoxLayout({
                style_class: 'eva-widget',
                orientation: Clutter.Orientation.VERTICAL,
            });
            tarjeta.add_child(new St.Label({text: widget.titulo ?? '', style_class: 'eva-widget-titulo'}));
            for (const l of widget.lineas ?? []) {
                const fila = new St.BoxLayout({style_class: 'eva-widget-fila'});
                fila.add_child(new St.Label({text: l.izq ?? '', style_class: 'eva-widget-izq', x_expand: true}));
                fila.add_child(new St.Label({
                    text: l.der ?? '',
                    style_class: `eva-widget-der ${ESTADOS.includes(l.estado) ? l.estado : ''}`,
                }));
                tarjeta.add_child(fila);
            }
            this._widgets.add_child(tarjeta);
        }
        this._ubicarWidgets();
    }
}
