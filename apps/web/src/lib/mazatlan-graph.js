// @ts-nocheck -- Moved from the old mazatlan/main.js with only a wrapper; typing it is separate work.
import EdgeCurveProgram, { EdgeCurvedDoubleArrowProgram } from '@sigma/edge-curve';
import Graph from 'graphology';
import { createNodeBorderProgram } from '@sigma/node-border';
import Sigma from 'sigma';
import { NodeCircleProgram, createNodeCompoundProgram } from 'sigma/rendering';
import { createNodeImageProgram } from '@sigma/node-image';
import noverlap from 'graphology-layout-noverlap';

/**
 * Draws the friends graph into the container.
 *
 * @param {HTMLElement} container Element that holds the canvas.
 * @returns {Sigma} The renderer, to kill when the page goes away.
 */
export function renderGraph(container) {
  const graph = new Graph();

  /*
   * Constants for node attributes that use an SVG as image
   */
  const nodeSvgAttributes = {
    size: 64,
    pictoColor: 'black',
    color: 'white',
  };

  graph.addNode('3091cd69', { ...nodeSvgAttributes, image: '/assets/avatars/3091cd69.svg' });
  graph.addNode('375ab366', { ...nodeSvgAttributes, image: '/assets/avatars/375ab366.svg' });
  graph.addNode('4d4c41cd', { ...nodeSvgAttributes, image: '/assets/avatars/4d4c41cd.svg' });
  graph.addNode('5d88ff89', { ...nodeSvgAttributes, image: '/assets/avatars/5d88ff89.svg' });
  graph.addNode('719c9ff9', { ...nodeSvgAttributes, image: '/assets/avatars/719c9ff9.svg' });
  graph.addNode('8fbdd1cd', { ...nodeSvgAttributes, image: '/assets/avatars/8fbdd1cd.svg' });
  graph.addNode('a958f17a', { ...nodeSvgAttributes, image: '/assets/avatars/a958f17a.svg' });

  graph.addEdge('5d88ff89', 'a958f17a', { size: 4, label: 'kissed' });

  graph.addNode('1612a0ea', { ...nodeSvgAttributes });

  graph.addEdge('1612a0ea', '3091cd69', { size: 4, label: 'kissed', curvature: 0.5 });
  graph.addEdge('719c9ff9', '1612a0ea', { size: 4, label: 'kissed', curvature: 0.5 });

  graph.addNode('f8d1bcd6', { ...nodeSvgAttributes });

  graph.addEdge('f8d1bcd6', '5d88ff89', { size: 4, label: 'kissed', curvature: 0.5 });
  graph.addEdge('4d4c41cd', 'f8d1bcd6', { size: 4, label: 'kissed', curvature: 0.5 });

  graph.addNode('d9559860', { ...nodeSvgAttributes });

  graph.addEdge('d9559860', '8fbdd1cd', { size: 4, label: 'kissed', curvature: 0.5 });
  graph.addEdge('d9559860', 'a958f17a', { size: 4, label: 'kissed', curvature: 0.5 });

  graph.addNode('4521d7cc', { ...nodeSvgAttributes });

  graph.addNode('d695449', { ...nodeSvgAttributes });

  graph.addNode('385bafbc', { ...nodeSvgAttributes });

  graph.addEdge('3091cd69', '385bafbc', { size: 4, label: 'kissed', curvature: 0.5 });
  graph.addEdge('385bafbc', 'd695449', { size: 4, label: 'kissed', curvature: 0.5 });
  graph.addEdge('d695449', '4521d7cc', { size: 4, label: 'kissed', curvature: 0.5 });
  graph.addEdge('4d4c41cd', '4521d7cc', { size: 4, label: 'kissed', curvature: 0.5 });

  graph.addEdge('d695449', '5d88ff89', { size: 4, label: 'kissed', curvature: 0.5 });

  graph.addNode('2eca4d2f', { ...nodeSvgAttributes });

  graph.addNode('d5f39b2e', { ...nodeSvgAttributes });

  graph.addNode('4ecdf16c', { ...nodeSvgAttributes });

  graph.addEdge('d9559860', '2eca4d2f', { size: 4, label: 'kissed', curvature: 0.5 });
  graph.addEdge('2eca4d2f', 'd5f39b2e', { size: 4, label: 'kissed', curvature: 0.5 });
  graph.addEdge('d5f39b2e', '4ecdf16c', { size: 4, label: 'kissed', curvature: 0.5 });
  graph.addEdge('4ecdf16c', '3091cd69', { size: 4, label: 'kissed', curvature: 0.5 });
  graph.addEdge('d5f39b2e', 'f8d1bcd6', { size: 4, label: 'kissed', curvature: 0.5 });

  graph.addNode('eea4a0b2', { ...nodeSvgAttributes });

  graph.addEdge('375ab366', 'eea4a0b2', { size: 4, label: 'married', curvature: 0.5 });

  graph.addNode('ed0d825c', { ...nodeSvgAttributes });

  graph.addEdge('eea4a0b2', 'ed0d825c', { size: 4, label: 'kissed', curvature: 0.5 });

  graph.addNode('daa21b1e', { ...nodeSvgAttributes });

  graph.addEdge('daa21b1e', 'ed0d825c', { size: 4, label: 'kissed', curvature: 0.5 });

  graph.addEdge('daa21b1e', '8fbdd1cd', { size: 4, label: 'kissed', curvature: 0.5 });

  graph.nodes().forEach((node, i) => {
    const angle = (i * 2 * Math.PI) / graph.order.valueOf();
    graph.setNodeAttribute(node, 'x', 256 * Math.cos(angle));
    graph.setNodeAttribute(node, 'y', 256 * Math.sin(angle));
  });

  const positions = noverlap(graph, {
    maxIterations: 32,
    settings: {
      gridSize: 1,
      margin: 16,
      ratio: 2,
      speed: 4,
    },
  });

  for (const node in positions) {
    const { x, y } = positions[node];
    graph.setNodeAttribute(node, 'x', x);
    graph.setNodeAttribute(node, 'y', y);
  }

  const NodePictogramProgram = createNodeImageProgram({
    padding: 0.0625,
    size: { mode: 'force', value: 512 },
    drawingMode: 'color',
    colorAttribute: 'pictoColor',
    debounceTimeout: 0,
  });

  const NodeBorderProgram = createNodeBorderProgram({
    borders: [{ size: { value: 0.0625 }, color: { attribute: 'pictoColor' } }],
  });

  const NodeProgram = createNodeCompoundProgram([
    NodeCircleProgram,
    NodePictogramProgram,
    NodeBorderProgram,
  ]);

  const renderer = new Sigma(graph, container, {
    labelSize: 16,
    zIndex: true,
    allowInvalidContainer: true,
    autoCenter: false,
    enableCameraRotation: false,
    autoRescale: true,
    minCameraRatio: 0.125,
    maxCameraRatio: 1.5,
    zoomToSizeRatioFunction: (size) => Math.sqrt(size) * 0.85,
    itemSizesReference: 'positions',
    cameraPanBoundaries: {
      tolerance: 128,
    },
    renderEdgeLabels: true,
    defaultNodeType: 'pictogram',
    defaultEdgeType: 'curvedDoubleArrow',
    edgeProgramClasses: {
      curve: EdgeCurveProgram,
      curvedDoubleArrow: EdgeCurvedDoubleArrowProgram,
    },
    nodeProgramClasses: {
      pictogram: NodeProgram,
    },
  });

  /*
   * Dark mode customization
   */
  const darkModeQuery = window.matchMedia('(prefers-color-scheme: dark)');
  let isDarkMode = darkModeQuery.matches;

  darkModeQuery.addEventListener('change', (e) => {
    isDarkMode = e.matches;
    renderer.refresh();
  });

  /**
   * @typedef {Object} State
   * @property {string} [hoveredNode]
   * @property {Set<string>} [hoveredNeighbors]
   */

  /** @type {State} */
  const state = {};

  let draggedNode = null;
  let isDragging = false;

  /**
   * @param {string} node
   */
  function setHoveredNode(node) {
    if (node) {
      state.hoveredNode = node;
      state.hoveredNeighbors = new Set(graph.neighbors(node));
    }

    if (!node) {
      state.hoveredNode = undefined;
      state.hoveredNeighbors = undefined;
    }

    renderer.refresh({
      skipIndexation: true,
    });
  }

  renderer.setSetting('nodeReducer', (node, data) => {
    /**
     * @type {Partial<import('sigma/types').NodeDisplayData>}
     */
    const res = { ...data };

    if (state.hoveredNeighbors && !state.hoveredNeighbors.has(node) && state.hoveredNode !== node) {
      res.label = '';
      res.color = isDarkMode ? '#161616' : '#ffffff';
      res.pictoColor = isDarkMode ? '#323232' : '#f6f6f6';
    }

    return res;
  });

  renderer.setSetting('edgeReducer', (edge, data) => {
    const res = { ...data };

    if (
      state.hoveredNode &&
      !graph
        .extremities(edge)
        .every((n) => n === state.hoveredNode || graph.areNeighbors(n, state.hoveredNode))
    ) {
      res.hidden = true;
    }

    return res;
  });

  renderer.on('enterNode', ({ node }) => {
    if (!isDragging) {
      setHoveredNode(node);
    }
  });

  renderer.on('leaveNode', () => {
    if (!isDragging) {
      setHoveredNode(undefined);
    }
  });

  renderer.on('downNode', (e) => {
    isDragging = true;
    draggedNode = e.node;
    graph.setNodeAttribute(e.node, 'zIndex', 1);
    if (!renderer.getCustomBBox()) renderer.setCustomBBox(renderer.getBBox());
  });

  renderer.on('moveBody', ({ event }) => {
    if (!isDragging || !draggedNode) return;

    const pos = renderer.viewportToGraph(event);
    const draggedX = pos.x;
    const draggedY = pos.y;

    graph.setNodeAttribute(draggedNode, 'x', draggedX);
    graph.setNodeAttribute(draggedNode, 'y', draggedY);

    event.preventSigmaDefault();
    event.original.preventDefault();
    event.original.stopPropagation();
  });

  const handleUp = ({ node }) => {
    if (node) {
      graph.removeNodeAttribute(node, 'zIndex');
    }
    isDragging = false;
    draggedNode = null;
  };

  renderer.on('upNode', handleUp);
  renderer.on('upStage', handleUp);

  return renderer;
}
