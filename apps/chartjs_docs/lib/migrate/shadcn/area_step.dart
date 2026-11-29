// Original code, not ported from Chart.js: a replica of the shadcn/ui demo "Area Chart - Step".
// ignore_for_file: lines_longer_than_80_chars, public_member_api_docs
// #docregion shadcn-area-step
import 'package:chartjs_docs/migrate/shadcn/shadcn_kit.dart';
import 'package:flutter_chartjs_port/flutter_chartjs_port.dart';
import 'package:material_ui/material_ui.dart';

const _months = ['January', 'February', 'March', 'April', 'May', 'June'];
const _desktop = <num>[186, 305, 237, 73, 209, 214];

ChartConfig _config(ShadcnTip tip) => ChartConfig(
  labels: _months,
  datasets: const [
    LineDataset(
      label: 'Desktop',
      data: .values(_desktop),
      // <Area type="step" fill="var(--color-desktop)" fillOpacity={0.4}
      // stroke="var(--color-desktop)" />: a fill to the bottom of the axis,
      // and the stroke of 1 px of Recharts.
      fill: .toOrigin,
      // type="step": the step is halfway between two points.
      stepped: SteppedLine.middle,
      backgroundColor: .constant(.solid(Color(0x668EC5FF))),
      borderColor: .constant(.solid(Shadcn.chart1)),
      borderWidth: 1,
      clip: ChartClip.none,
      // No dots, and the active dot of Recharts on a hover: 4 px.
      pointRadius: .constant(0),
      pointHoverRadius: .constant(4),
      pointBackgroundColor: .constant(.solid(Shadcn.chart1)),
      pointHoverBackgroundColor: .constant(.solid(Shadcn.chart1)),
      pointHoverBorderWidth: .constant(0),
    ),
  ],
  // The 16:9 of ChartContainer, and margin={{left: 12, right: 12}}.
  aspectRatio: 16 / 9,
  padding: const EdgeInsets.symmetric(horizontal: 12),
  // <ChartTooltip cursor={false} content={<ChartTooltipContent hideLabel />} />,
  // with the icon `Activity` of lucide in chartConfig.
  pluginOptions: [
    shadcnTooltip(
      tip,
      const ShadcnTooltipContent(
        hideLabel: true,
        icons: {'Desktop': Icons.monitor_heart},
      ),
    ),
    shadcnNoLegend,
  ],
  interaction: shadcnInteraction(),
  animation: shadcnLineAnimation,
  scales: [
    // <XAxis dataKey="month" tickLine={false} axisLine={false} tickMargin={8} ...>
    shadcnCategoryAxis(),
    // <CartesianGrid vertical={false} />
    shadcnValueAxis(_desktop),
  ],
);

class const ShadcnAreaStep({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const ShadcnCard(
    title: 'Area Chart - Step',
    description: 'Showing total visitors for the last 6 months',
    footer: 'January - June 2024',
    chart: ShadcnChart(
      config: _config,
      semanticLabel: 'Area chart of the desktop visitors from January to June',
    ),
  );
}
// #enddocregion shadcn-area-step

void main() {
  Chart.register(registerables);
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          padding: EdgeInsets.all(12),
          child: ShadcnAreaStep(),
        ),
      ),
    ),
  );
}
